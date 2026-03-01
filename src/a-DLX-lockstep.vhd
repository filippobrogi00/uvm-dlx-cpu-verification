library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.myTypes.all;

entity DLX_lockstep is
  generic (
    IR_SIZE : integer := 32; -- Instruction Register Size
    PC_SIZE : integer := 32  -- Program Counter Size
  );
  port (
    Clk             : in  std_logic;
    nRst            : in  std_logic; -- Active Low
    MismatchFlag_out: out std_logic  -- HIGH when lockstep datapath output differs from main datapath
  );
end entity DLX_lockstep;

architecture dlx_rtl of DLX_lockstep is

  --------------------------------------------------------------------
  -- Components Declaration
  --------------------------------------------------------------------

  component IRAM is
    generic (
      RAM_DEPTH : integer := 48;
      I_SIZE    : integer := 32
    );
    port (
      nRst : in  std_logic;
      Addr : in  std_logic_vector(PC_SIZE - 1 downto 0);
      Dout : out std_logic_vector(IR_SIZE - 1 downto 0)
    );
  end component IRAM;

  component DRAM is
    generic (
      RAM_DEPTH : integer := 48;
      D_SIZE    : integer := 32
    );
    port (
      nRst    : in  std_logic;
      DRAM_WE : in  std_logic;
      DRAM_RE : in  std_logic;
      DataIN  : in  std_logic_vector(D_SIZE - 1 downto 0);
      Addr    : in  std_logic_vector(D_SIZE - 1 downto 0);
      Dout    : out std_logic_vector(D_SIZE - 1 downto 0)
    );
  end component DRAM;

  component DATAPATH is
    generic (
      IR_SIZE         : integer := 32;
      OPERAND_SIZE    : integer := 5;
      I_TYPE_IMM_SIZE : integer := 16;
      J_TYPE_IMM_SIZE : integer := 26
    );
    port (
      CLK             : in  std_logic;
      nRst            : in  std_logic;
      DP_to_DLX_PC    : out std_logic_vector(IR_SIZE - 1 downto 0);
      DLX_PC_to_DP    : in  std_logic_vector(IR_SIZE - 1 downto 0);
      DLX_IR_to_DP    : in  std_logic_vector(IR_SIZE - 1 downto 0);
      DRAM_Addr       : out std_logic_vector(IR_SIZE - 1 downto 0);
      DRAM_DATA       : out std_logic_vector(IR_SIZE - 1 downto 0);
      DRAM_OUT        : in  std_logic_vector(IR_SIZE - 1 downto 0);
      IR_LATCH_EN     : in  std_logic;
      NPC_LATCH_EN    : in  std_logic;
      RegA_LATCH_EN   : in  std_logic;
      SIGN_UNSIGN_EN  : in  std_logic;
      RegIMM_LATCH_EN : in  std_logic;
      JAL_EN          : in  std_logic;
      MUX_A_SEL       : in  std_logic;
      MUX_B_SEL       : in  std_logic;
      ALU_OUTREG_EN   : in  std_logic;
      EQ_COND         : in  std_logic;
      JMP             : in  std_logic;
      EQZ_NEQZ        : in  std_logic;
      DP_ALU_OPCODE   : in  aluOp;
      DRAM_WE         : in  std_logic;
      LMD_LATCH_EN    : in  std_logic;
      JUMP_EN         : in  std_logic;
      PC_LATCH_EN     : in  std_logic;
      WB_MUX_SEL      : in  std_logic;
      RF_WE           : in  std_logic;
      ALU_OUT         : out std_logic_vector(IR_SIZE - 1 downto 0)
    );
  end component DATAPATH;

  component dlx_cu is
    generic (
      MICROCODE_MEM_SIZE : integer := 62;
      FUNC_SIZE          : integer := 11;
      OP_CODE_SIZE       : integer := 6;
      IR_SIZE            : integer := 32;
      CW_SIZE            : integer := 18
    );
    port (
      Clk             : in  std_logic;
      nRst            : in  std_logic;
      IR_IN           : in  std_logic_vector(IR_SIZE - 1 downto 0);
      IR_LATCH_EN     : out std_logic;
      NPC_LATCH_EN    : out std_logic;
      RegA_LATCH_EN   : out std_logic;
      SIGN_UNSIGN_EN  : out std_logic;
      RegIMM_LATCH_EN : out std_logic;
      JAL_EN          : out std_logic;
      MUXA_SEL        : out std_logic;
      MUXB_SEL        : out std_logic;
      ALU_OUTREG_EN   : out std_logic;
      EQ_COND         : out std_logic;
      JMP             : out std_logic;
      EQZ_NEQZ        : out std_logic;
      ALU_OPCODE      : out aluOp;
      DRAM_WE         : out std_logic;
      LMD_LATCH_EN    : out std_logic;
      JUMP_EN         : out std_logic;
      PC_LATCH_EN     : out std_logic;
      WB_MUX_SEL      : out std_logic;
      RF_WE           : out std_logic
    );
  end component dlx_cu;

  ----------------------------------------------------------------
  -- Signals Declaration
  ----------------------------------------------------------------

  signal global_nRst: std_logic;  -- obtained with lockstep

  signal IR            : std_logic_vector(IR_SIZE - 1 downto 0);
  signal PC            : std_logic_vector(PC_SIZE - 1 downto 0);
  signal IRam_DOut     : std_logic_vector(IR_SIZE - 1 downto 0);
  signal PC_to_IRAM    : std_logic_vector(PC_SIZE - 1 downto 0);

  signal DRAM_ADDR_i   : std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_DATAIN_i : std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_OUT_i    : std_logic_vector(IR_SIZE - 1 downto 0);

  signal PC_BUS        : std_logic_vector(PC_SIZE - 1 downto 0);

  -- Control Unit outputs (driven to main datapath directly)
  signal IR_LATCH_EN_i     : std_logic;
  signal NPC_LATCH_EN_i    : std_logic;
  signal JAL_EN_i          : std_logic;
  signal RegA_LATCH_EN_i   : std_logic;
  signal SIGN_UNSIGN_EN_i  : std_logic;
  signal RegIMM_LATCH_EN_i : std_logic;
  signal EQ_COND_i         : std_logic;
  signal JMP_i             : std_logic;
  signal EQZ_NEQZ_i        : std_logic;
  signal ALU_OPCODE_i      : aluOp;
  signal MUX_A_SEL_i       : std_logic;
  signal MUX_B_SEL_i       : std_logic;
  signal ALU_OUTREG_EN_i   : std_logic;
  signal DRAM_WE_i         : std_logic;
  signal LMD_LATCH_EN_i    : std_logic;
  signal PC_LATCH_EN_i     : std_logic;
  signal JUMP_EN_i         : std_logic;
  signal WB_MUX_SEL_i      : std_logic;
  signal RF_WE_i           : std_logic;

  -- Main datapath ALU output
  signal ALU_OUT_main      : std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_ADDR_main    : std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_DATA_main    : std_logic_vector(IR_SIZE - 1 downto 0);

  ----------------------------------------------------------------
  -- LOCKSTEP: delayed inputs for shadow datapath (1-cycle delay)
  ----------------------------------------------------------------

  -- Delayed control signals (registered by 1 clock)
  signal d_IR_LATCH_EN     : std_logic;
  signal d_NPC_LATCH_EN    : std_logic;
  signal d_JAL_EN          : std_logic;
  signal d_RegA_LATCH_EN   : std_logic;
  signal d_SIGN_UNSIGN_EN  : std_logic;
  signal d_RegIMM_LATCH_EN : std_logic;
  signal d_EQ_COND         : std_logic;
  signal d_JMP             : std_logic;
  signal d_EQZ_NEQZ        : std_logic;
  signal d_ALU_OPCODE      : aluOp;
  signal d_MUX_A_SEL       : std_logic;
  signal d_MUX_B_SEL       : std_logic;
  signal d_ALU_OUTREG_EN   : std_logic;
  signal d_DRAM_WE         : std_logic;
  signal d_LMD_LATCH_EN    : std_logic;
  signal d_PC_LATCH_EN     : std_logic;
  signal d_JUMP_EN         : std_logic;
  signal d_WB_MUX_SEL      : std_logic;
  signal d_RF_WE           : std_logic;

  -- Delayed data inputs to shadow datapath
  signal d_PC              : std_logic_vector(PC_SIZE - 1 downto 0);
  signal d_IR              : std_logic_vector(IR_SIZE - 1 downto 0);
  signal d_DRAM_OUT        : std_logic_vector(IR_SIZE - 1 downto 0);

  -- Shadow datapath outputs (not used to drive anything real)
  signal ALU_OUT_shadow    : std_logic_vector(IR_SIZE - 1 downto 0);
  signal PC_BUS_shadow     : std_logic_vector(PC_SIZE - 1 downto 0);
  signal DRAM_ADDR_shadow  : std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_DATA_shadow  : std_logic_vector(IR_SIZE - 1 downto 0);

  -- Delayed main outputs (to compare at the same cycle as shadow outputs)
  signal d_ALU_OUT_main    : std_logic_vector(IR_SIZE - 1 downto 0);
  signal d_PC_BUS_main     : std_logic_vector(PC_SIZE - 1 downto 0);
  signal d_DRAM_ADDR_main  : std_logic_vector(IR_SIZE - 1 downto 0);
  signal d_DRAM_DATA_main  : std_logic_vector(IR_SIZE - 1 downto 0);

begin -- DLX
  global_nRst <= not((not (nRst)) or MismatchFlag_out);
  ----------------------------------------------------------------
  -- Main DATAPATH instantiation
  ----------------------------------------------------------------
  DATAPATH_Inst : component DATAPATH
    port map(
      CLK             => Clk,
      nRst            => global_nRst,
      DP_to_DLX_PC    => PC_BUS,
      DLX_PC_to_DP    => PC,
      DLX_IR_to_DP    => IR,
      DP_ALU_OPCODE   => ALU_OPCODE_i,
      DRAM_Addr       => DRAM_ADDR_main,
      DRAM_DATA       => DRAM_DATA_main,
      DRAM_Out        => DRAM_OUT_i,
      IR_LATCH_EN     => IR_LATCH_EN_i,
      NPC_LATCH_EN    => NPC_LATCH_EN_i,
      RegA_LATCH_EN   => RegA_LATCH_EN_i,
      SIGN_UNSIGN_EN  => SIGN_UNSIGN_EN_i,
      RegIMM_LATCH_EN => RegIMM_LATCH_EN_i,
      JAL_EN          => JAL_EN_i,
      MUX_A_SEL       => MUX_A_SEL_i,
      MUX_B_SEL       => MUX_B_SEL_i,
      ALU_OUTREG_EN   => ALU_OUTREG_EN_i,
      EQ_COND         => EQ_COND_i,
      JMP             => JMP_i,
      EQZ_NEQZ        => EQZ_NEQZ_i,
      DRAM_WE         => DRAM_WE_i,
      LMD_LATCH_EN    => LMD_LATCH_EN_i,
      JUMP_EN         => JUMP_EN_i,
      PC_LATCH_EN     => PC_LATCH_EN_i,
      WB_MUX_SEL      => WB_MUX_SEL_i,
      RF_WE           => RF_WE_i,
      ALU_OUT         => ALU_OUT_main
    );

  -- Route DRAM signals through (shadow uses delayed versions separately)
  DRAM_ADDR_i   <= DRAM_ADDR_main;
  DRAM_DATAIN_i <= DRAM_DATA_main;

  ----------------------------------------------------------------
  -- IR Register
  ----------------------------------------------------------------
  IR_P : process (Clk, global_nRst) is
  begin
    if (global_nRst = '0') then
      IR <= (others => '0');
    elsif (Clk'event and Clk = '1') then
      if (IR_LATCH_EN_i = '1') then
        IR <= IRam_DOut;
      end if;
    end if;
  end process IR_P;

  ----------------------------------------------------------------
  -- PC Register
  ----------------------------------------------------------------
  PC_P : process (Clk, global_nRst) is
  begin
    if (global_nRst = '0') then
      PC <= (others => '0');
    elsif (Clk'event and Clk = '1') then
      if (PC_LATCH_EN_i = '1') then
        PC <= PC_BUS;
      end if;
    end if;
  end process PC_P;

  ----------------------------------------------------------------
  -- Control Unit
  ----------------------------------------------------------------
  CU_I : component dlx_cu
    port map(
      Clk             => Clk,
      nRst            => global_nRst,
      IR_IN           => IRam_DOut,
      IR_LATCH_EN     => IR_LATCH_EN_i,
      NPC_LATCH_EN    => NPC_LATCH_EN_i,
      RegA_LATCH_EN   => RegA_LATCH_EN_i,
      SIGN_UNSIGN_EN  => SIGN_UNSIGN_EN_i,
      RegIMM_LATCH_EN => RegIMM_LATCH_EN_i,
      JAL_EN          => JAL_EN_i,
      MUXA_SEL        => MUX_A_SEL_i,
      MUXB_SEL        => MUX_B_SEL_i,
      ALU_OUTREG_EN   => ALU_OUTREG_EN_i,
      EQ_COND         => EQ_COND_i,
      JMP             => JMP_i,
      EQZ_NEQZ        => EQZ_NEQZ_i,
      ALU_OPCODE      => ALU_OPCODE_i,
      DRAM_WE         => DRAM_WE_i,
      LMD_LATCH_EN    => LMD_LATCH_EN_i,
      JUMP_EN         => JUMP_EN_i,
      PC_LATCH_EN     => PC_LATCH_EN_i,
      WB_MUX_SEL      => WB_MUX_SEL_i,
      RF_WE           => RF_WE_i
    );

  ----------------------------------------------------------------
  -- IRAM
  ----------------------------------------------------------------
  PC_to_IRAM <= to_StdLogicVector(to_bitvector(PC) srl 2);

  IRAM_I : component IRAM
    generic map(
      I_SIZE    => DLX_RAM_SIZE,
      RAM_DEPTH => DLX_IRAM_DEPTH
    )
    port map(
      nRst => global_nRst,
      Addr => PC_to_IRAM,
      Dout => IRam_DOut
    );

  ----------------------------------------------------------------
  -- DRAM
  ----------------------------------------------------------------
  DRAM_I : component DRAM
    generic map(
      D_SIZE    => DLX_RAM_SIZE,
      RAM_DEPTH => DLX_DRAM_DEPTH
    )
    port map(
      nRst    => global_nRst,
      DRAM_WE => DRAM_WE_i,
      DRAM_RE => LMD_LATCH_EN_i,
      DataIN  => DRAM_DATAIN_i,
      ADDR    => DRAM_ADDR_i,
      Dout    => DRAM_OUT_i
    );

  ----------------------------------------------------------------
  -- LOCKSTEP: 1-cycle delay registers
  --   All inputs to the shadow datapath are delayed by 1 cycle,
  --   and the main datapath outputs are delayed by 1 cycle as well,
  --   so both are aligned in time for comparison.
  ----------------------------------------------------------------
  LOCKSTEP_DELAY_P : process (Clk, global_nRst) is
  begin
    if (global_nRst = '0') then
      -- Delayed control signals
      d_IR_LATCH_EN     <= '0';
      d_NPC_LATCH_EN    <= '0';
      d_JAL_EN          <= '0';
      d_RegA_LATCH_EN   <= '0';
      d_SIGN_UNSIGN_EN  <= '0';
      d_RegIMM_LATCH_EN <= '0';
      d_EQ_COND         <= '0';
      d_JMP             <= '0';
      d_EQZ_NEQZ        <= '0';
      d_MUX_A_SEL       <= '0';
      d_MUX_B_SEL       <= '0';
      d_ALU_OUTREG_EN   <= '0';
      d_DRAM_WE         <= '0';
      d_LMD_LATCH_EN    <= '0';
      d_PC_LATCH_EN     <= '0';
      d_JUMP_EN         <= '0';
      d_WB_MUX_SEL      <= '0';
      d_RF_WE           <= '0';
      -- Delayed data inputs
      d_PC              <= (others => '0');
      d_IR              <= (others => '0');
      d_DRAM_OUT        <= (others => '0');
      -- Delayed main outputs (for comparison)
      d_ALU_OUT_main    <= (others => '0');
      d_PC_BUS_main     <= (others => '0');
      d_DRAM_ADDR_main  <= (others => '0');
      d_DRAM_DATA_main  <= (others => '0');
    elsif (Clk'event and Clk = '1') then
      -- Delay control signals by 1 cycle
      d_IR_LATCH_EN     <= IR_LATCH_EN_i;
      d_NPC_LATCH_EN    <= NPC_LATCH_EN_i;
      d_JAL_EN          <= JAL_EN_i;
      d_RegA_LATCH_EN   <= RegA_LATCH_EN_i;
      d_SIGN_UNSIGN_EN  <= SIGN_UNSIGN_EN_i;
      d_RegIMM_LATCH_EN <= RegIMM_LATCH_EN_i;
      d_EQ_COND         <= EQ_COND_i;
      d_JMP             <= JMP_i;
      d_EQZ_NEQZ        <= EQZ_NEQZ_i;
      d_MUX_A_SEL       <= MUX_A_SEL_i;
      d_MUX_B_SEL       <= MUX_B_SEL_i;
      d_ALU_OUTREG_EN   <= ALU_OUTREG_EN_i;
      d_DRAM_WE         <= DRAM_WE_i;
      d_LMD_LATCH_EN    <= LMD_LATCH_EN_i;
      d_PC_LATCH_EN     <= PC_LATCH_EN_i;
      d_JUMP_EN         <= JUMP_EN_i;
      d_WB_MUX_SEL      <= WB_MUX_SEL_i;
      d_RF_WE           <= RF_WE_i;
      -- Delay data inputs by 1 cycle
      d_PC              <= PC;
      d_IR              <= IR;
      d_DRAM_OUT        <= DRAM_OUT_i;
      -- Delay main datapath outputs by 1 cycle (to align with shadow outputs)
      d_ALU_OUT_main    <= ALU_OUT_main;
      d_PC_BUS_main     <= PC_BUS;
      d_DRAM_ADDR_main  <= DRAM_ADDR_main;
      d_DRAM_DATA_main  <= DRAM_DATA_main;
    end if;
  end process LOCKSTEP_DELAY_P;

  -- aluOp delay must be done with a concurrent signal assignment
  -- (or an extra signal) because it is a custom type.
  -- It is already handled inside the process above via d_ALU_OPCODE.
  -- We need a separate signal for the aluOp delayed type:
  LOCKSTEP_ALUOP_P : process (Clk, global_nRst) is
  begin
    if (global_nRst = '0') then
      d_ALU_OPCODE <= NOP; -- assumes aluOp has a default/reset
    elsif (Clk'event and Clk = '1') then
      d_ALU_OPCODE <= ALU_OPCODE_i;
    end if;
  end process LOCKSTEP_ALUOP_P;

  ----------------------------------------------------------------
  -- LOCKSTEP Shadow Datapath Instantiation
  ----------------------------------------------------------------
  DATAPATH_SHADOW : component DATAPATH
    port map(
      CLK             => Clk,
      nRst            => global_nRst,
      DP_to_DLX_PC    => PC_BUS_shadow,
      DLX_PC_to_DP    => d_PC,
      DLX_IR_to_DP    => d_IR,
      DP_ALU_OPCODE   => d_ALU_OPCODE,
      DRAM_Addr       => DRAM_ADDR_shadow,
      DRAM_DATA       => DRAM_DATA_shadow,
      DRAM_Out        => d_DRAM_OUT,
      IR_LATCH_EN     => d_IR_LATCH_EN,
      NPC_LATCH_EN    => d_NPC_LATCH_EN,
      RegA_LATCH_EN   => d_RegA_LATCH_EN,
      SIGN_UNSIGN_EN  => d_SIGN_UNSIGN_EN,
      RegIMM_LATCH_EN => d_RegIMM_LATCH_EN,
      JAL_EN          => d_JAL_EN,
      MUX_A_SEL       => d_MUX_A_SEL,
      MUX_B_SEL       => d_MUX_B_SEL,
      ALU_OUTREG_EN   => d_ALU_OUTREG_EN,
      EQ_COND         => d_EQ_COND,
      JMP             => d_JMP,
      EQZ_NEQZ        => d_EQZ_NEQZ,
      DRAM_WE         => d_DRAM_WE,
      LMD_LATCH_EN    => d_LMD_LATCH_EN,
      JUMP_EN         => d_JUMP_EN,
      PC_LATCH_EN     => d_PC_LATCH_EN,
      WB_MUX_SEL      => d_WB_MUX_SEL,
      RF_WE           => d_RF_WE,
      ALU_OUT         => ALU_OUT_shadow
    );
	----------------------------------------------------------------
	-- Mismatch Detection with startup inhibit
	----------------------------------------------------------------
	MISMATCH_P : process (Clk, global_nRst) is
		variable startup_cnt : integer range 0 to 7 := 0;  -- inhibit for first N cycles
	begin
		if (global_nRst = '0') then
			MismatchFlag_out <= '0';
			startup_cnt      := 0;
		elsif (Clk'event and Clk = '1') then
			if startup_cnt < 7 then
				-- Shadow pipeline not yet filled: suppress comparison
				startup_cnt      := startup_cnt + 1;
				MismatchFlag_out <= '0';
			elsif (ALU_OUT_shadow   /= d_ALU_OUT_main   or
						 PC_BUS_shadow    /= d_PC_BUS_main    or
						 DRAM_ADDR_shadow /= d_DRAM_ADDR_main or
						 DRAM_DATA_shadow /= d_DRAM_DATA_main) then
				MismatchFlag_out <= '1';
			else
				MismatchFlag_out <= '0';
			end if;
		end if;
	end process MISMATCH_P;

end architecture dlx_rtl;
