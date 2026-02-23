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
    Clk                : in std_logic;
    nRst               : in std_logic; -- Active Low
    -- /* VERIFICATION SIGNALS */
    -- "Verification Mode", 1 when DRAM is driven by verification environment
    DLX_VERIF_MODE     : in std_logic;
    -- IRAM inputs driven by the verification environment
    DLX_DRAM_WE_in     : in std_logic;
    DLX_DRAM_RE_in     : in std_logic;
    DLX_DRAM_ADDR_in   : in std_logic_vector(DRAM_SIZE - 1 downto 0);
    DLX_DRAM_DATAIN_in : in std_logic_vector(DRAM_SIZE - 1 downto 0);
    -- IRAM Output
    -- WARN: If there is no read operation currently being performed, 
    -- the output is referred to the most recently performed read operation.
    DLX_DRAM_Out       : out std_logic_vector(DRAM_SIZE - 1 downto 0);

    MismatchFlag_out  : out std_logic
  );
end entity DLX_lockstep;

architecture dlx_rtl of DLX_lockstep is

  --------------------------------------------------------------------
  -- Components Declaration
  --------------------------------------------------------------------

  -- ********************************* MUX DECLARATION (Verification) *********************************
  component NBit_2to1MUX is
    generic (N : integer := 1);
    port (
      A, B : in std_logic_vector(N - 1 downto 0);
      S    : in std_logic;
      Y    : out std_logic_vector(N - 1 downto 0));
  end component;

  -- ********************************* INSTRUCTION RAM DECLARATION *********************************
  component IRAM is
    generic (
      RAM_DEPTH : integer := 48;
      I_SIZE    : integer := 32
    );
    port (
      nRst : in std_logic;
      Addr : in std_logic_vector(PC_SIZE - 1 downto 0);
      Dout : out std_logic_vector(IR_SIZE - 1 downto 0)
    );
  end component IRAM;

  -- ********************************* DATA RAM DECLARATION *********************************
  component DRAM is
    generic (
      RAM_DEPTH : integer := 48;
      D_SIZE    : integer := 32
    );
    port (
      nRst    : in std_logic;
      DRAM_WE : in std_logic;
      DRAM_RE : in std_logic;
      DataIN  : in std_logic_vector(D_SIZE - 1 downto 0);
      Addr    : in std_logic_vector(D_SIZE - 1 downto 0);
      Dout    : out std_logic_vector(D_SIZE - 1 downto 0)
    );
  end component DRAM;

  -- ********************************* DATAPATH DECLARATION *********************************
  component DATAPATH is
    generic (
      IR_SIZE         : integer := 32;
      OPERAND_SIZE    : integer := 5;
      I_TYPE_IMM_SIZE : integer := 16;
      J_TYPE_IMM_SIZE : integer := 26
    );
    port (
      -- Other Pins
      CLK             : in std_logic;
      nRst            : in std_logic;
      DP_to_DLX_PC    : out std_logic_vector(IR_SIZE - 1 downto 0);
      DLX_PC_to_DP    : in std_logic_vector(IR_SIZE - 1 downto 0);
      DLX_IR_to_DP    : in std_logic_vector(IR_SIZE - 1 downto 0);

      -- DRAM Connections
      DRAM_Addr       : out std_logic_vector(IR_SIZE - 1 downto 0);
      DRAM_DATA       : out std_logic_vector(IR_SIZE - 1 downto 0);
      DRAM_OUT        : in std_logic_vector(IR_SIZE - 1 downto 0);

      --- PIPELINE CONTROL SIGNAL INPUTS ---
      -- IF Control Signals - STAGE 1
      IR_LATCH_EN     : in std_logic;
      NPC_LATCH_EN    : in std_logic;

      -- ID Control Signals - STAGE 2
      RegA_LATCH_EN   : in std_logic;
      -- RegB_LATCH_EN        : IN std_logic;
      SIGN_UNSIGN_EN  : in std_logic;
      RegIMM_LATCH_EN : in std_logic;
      JAL_EN          : in std_logic;

      -- EX Control Signals - STAGE 3
      MUX_A_SEL       : in std_logic;
      MUX_B_SEL       : in std_logic;
      ALU_OUTREG_EN   : in std_logic;
      EQ_COND         : in std_logic;
      JMP             : in std_logic;
      EQZ_NEQZ        : in std_logic;

      -- ALU Operation Code
      DP_ALU_OPCODE   : in aluOp;

      -- MEM Control Signals - STAGE 4
      DRAM_WE         : in std_logic;
      LMD_LATCH_EN    : in std_logic;
      JUMP_EN         : in std_logic;
      PC_LATCH_EN     : in std_logic;

      -- WB Control signals - STAGE 5
      WB_MUX_SEL      : in std_logic;
      RF_WE           : in std_logic;
      -- DEBUG:
      ALU_OUT         : out std_logic_vector(IR_SIZE - 1 downto 0)
    );
  end component DATAPATH;

  -- ********************************* CONTROL UNIT DECLARATION *********************************
  component dlx_cu is
    generic (
      MICROCODE_MEM_SIZE : integer := 62;
      FUNC_SIZE          : integer := 11;
      OP_CODE_SIZE       : integer := 6;
      -- ALU_OPC_SIZE       :     integer := 6;  -- ALU Op Code Word Size
      IR_SIZE            : integer := 32;
      CW_SIZE            : integer := 18
    );
    port (
      Clk             : in std_logic;
      nRst            : in std_logic;

      -- Instruction Register
      IR_IN           : in std_logic_vector(IR_SIZE - 1 downto 0);

      -- IF Control Signal - STAGE 1
      IR_LATCH_EN     : out std_logic;
      NPC_LATCH_EN    : out std_logic;

      -- ID Control Signals - STAGE 2
      RegA_LATCH_EN   : out std_logic;
      -- RegB_LATCH_EN      : out std_logic;  -- Register B Latch Enable
      SIGN_UNSIGN_EN  : out std_logic;
      RegIMM_LATCH_EN : out std_logic;
      JAL_EN          : out std_logic;

      -- EX Control Signals - STAGE 3
      MUXA_SEL        : out std_logic;
      MUXB_SEL        : out std_logic;
      ALU_OUTREG_EN   : out std_logic;
      EQ_COND         : out std_logic;
      JMP             : out std_logic;
      EQZ_NEQZ        : out std_logic;

      -- ALU Operation Code
      ALU_OPCODE      : out aluOp;

      -- MEM Control Signals - STAGE 4
      DRAM_WE         : out std_logic;
      LMD_LATCH_EN    : out std_logic;
      JUMP_EN         : out std_logic;
      PC_LATCH_EN     : out std_logic;

      -- WB Control signals - STAGE 5
      WB_MUX_SEL      : out std_logic;
      RF_WE           : out std_logic
    );
  end component dlx_cu;

  -- ******************************* DELAY REGISTER FOR LOCKSTEP ********************************

  component NBit_Reg is
    generic (
      N : integer := 4
    );
    port (
      CLK   : in std_logic;
      nRST  : in std_logic;
      LD_EN : in std_logic;
      D     : in std_logic_vector(N - 1 downto 0);
      Q     : out std_logic_vector(N - 1 downto 0)
    );
  end component NBit_Reg;
  ----------------------------------------------------------------
  -- Signals Declaration
  ----------------------------------------------------------------

  -- Instruction Register (IR) and Program Counter (PC) declaration
  signal IR                : std_logic_vector(IR_SIZE - 1 downto 0);
  signal PC                : std_logic_vector(PC_SIZE - 1 downto 0);

  -- Instruction Ram Bus signals
  signal IRam_DOut         : std_logic_vector(IR_SIZE - 1 downto 0);
  signal IRAM_ADDR         : std_logic_vector(IR_SIZE - 1 downto 0);

  -- Data Ram Bus signals
  signal DRAM_ADDR_i       : std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_DATAIN_i     : std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_OUT_i        : std_logic_vector(IR_SIZE - 1 downto 0);

  signal DRAM_OUT_i_lockstep  : std_logic_vector(IR_SIZE - 1 downto 0);

  -- Datapath Bus signal
  signal PC_BUS            : std_logic_vector(PC_SIZE - 1 downto 0); -- Connects Next PC from Datapath to DLX.

  -- Other signals
  signal PC_to_IRAM        : std_logic_vector(PC_SIZE - 1 downto 0); -- Connects PC Register with Address input to IRAM.

  -- Control Unit Bus signals
  -- STAGE 1 CONTROL SIGNALS
  signal IR_LATCH_EN_i     : std_logic;
  signal NPC_LATCH_EN_i    : std_logic;

  -- STAGE 2 CONTROL SIGNALS
  signal JAL_EN_i          : std_logic;
  signal RegA_LATCH_EN_i   : std_logic;
  -- signal RegB_LATCH_EN_i : std_logic;
  signal SIGN_UNSIGN_EN_i  : std_logic;
  signal RegIMM_LATCH_EN_i : std_logic;

  -- STAGE 3 CONTROL SIGNALS
  signal EQ_COND_i         : std_logic;
  signal JMP_i             : std_logic;
  signal EQZ_NEQZ_i        : std_logic;
  signal ALU_OPCODE_i      : aluOp;
  signal MUX_A_SEL_i       : std_logic;
  signal MUX_B_SEL_i       : std_logic;
  signal ALU_OUTREG_EN_i   : std_logic;
  
  -- STAGE 4 CONTROL SIGNALS
  signal DRAM_WE_i         : std_logic;
  signal LMD_LATCH_EN_i    : std_logic;
  signal PC_LATCH_EN_i     : std_logic;
  signal JUMP_EN_i         : std_logic;

  -- STAGE 5 CONTROL SIGNALS
  signal WB_MUX_SEL_i      : std_logic;
  signal RF_WE_i           : std_logic;

  -- ALU OUT DEBUG SIGNAL
  signal ALU_OUT           : std_logic_vector(IR_SIZE - 1 downto 0);
  -- /* VERIFICATION SIGNALS */
  -- Input signals to the DRAM after the MUX barrier 
  signal DRAM_WE_muxed     : std_logic;
  signal DRAM_RE_muxed     : std_logic;
  signal DRAM_DATAIN_muxed : std_logic_vector(DRAM_SIZE - 1 downto 0);
  signal DRAM_ADDR_muxed   : std_logic_vector(DRAM_SIZE - 1 downto 0);


  -- Lockstep Signals

  -- Instruction Register (IR) and Program Counter (PC) declaration
  signal IR_lockstep       : std_logic_vector(IR_SIZE - 1 downto 0);
  signal PC_lockstep       : std_logic_vector(PC_SIZE - 1 downto 0);
  signal next_IR_lockstep       : std_logic_vector(IR_SIZE - 1 downto 0);
  signal next_PC_lockstep       : std_logic_vector(PC_SIZE - 1 downto 0);

  -- Data Ram Bus signals
  signal DRAM_ADDR_lockstep: std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_DATA_lockstep: std_logic_vector(IR_SIZE - 1 downto 0);

  signal DRAM_ADDR_i_delay       : std_logic_vector(IR_SIZE - 1 downto 0);
  signal DRAM_DATAIN_i_delay     : std_logic_vector(IR_SIZE - 1 downto 0);
  signal nextDRAM_ADDR_i_delay       : std_logic_vector(IR_SIZE - 1 downto 0);
  signal nextDRAM_DATAIN_i_delay     : std_logic_vector(IR_SIZE - 1 downto 0);

  -- Datapath Bus signal
  signal PC_BUS_lockstep   : std_logic_vector(PC_SIZE - 1 downto 0);
  
  signal PC_BUS_delay : std_logic_vector(PC_SIZE - 1 downto 0);
  signal nextPC_BUS_delay : std_logic_vector(PC_SIZE - 1 downto 0);

  -- STAGE 1 CONTROL SIGNALS
  signal IR_LATCH_EN_i_lockstep     : std_logic;
  signal NPC_LATCH_EN_i_lockstep    : std_logic;
  signal next_IR_LATCH_EN_i_lockstep     : std_logic;
  signal next_NPC_LATCH_EN_i_lockstep    : std_logic;

  -- STAGE 2 CONTROL SIGNALS
  signal JAL_EN_i_lockstep          : std_logic;
  signal RegA_LATCH_EN_i_lockstep   : std_logic;
  signal SIGN_UNSIGN_EN_i_lockstep  : std_logic;
  signal RegIMM_LATCH_EN_i_lockstep : std_logic;
  signal next_JAL_EN_i_lockstep          : std_logic;
  signal next_RegA_LATCH_EN_i_lockstep   : std_logic;
  signal next_SIGN_UNSIGN_EN_i_lockstep  : std_logic;
  signal next_RegIMM_LATCH_EN_i_lockstep : std_logic;

  -- STAGE 3 CONTROL SIGNALS
  signal EQ_COND_i_lockstep       : std_logic;
  signal JMP_i_lockstep           : std_logic;
  signal EQZ_NEQZ_i_lockstep      : std_logic;
  signal ALU_OPCODE_i_lockstep    : aluOp;
  signal MUX_A_SEL_i_lockstep     : std_logic;
  signal MUX_B_SEL_i_lockstep     : std_logic;
  signal ALU_OUTREG_EN_i_lockstep : std_logic;
  signal next_EQ_COND_i_lockstep       : std_logic;
  signal next_JMP_i_lockstep           : std_logic;
  signal next_EQZ_NEQZ_i_lockstep      : std_logic;
  signal next_ALU_OPCODE_i_lockstep    : aluOp;
  signal next_MUX_A_SEL_i_lockstep     : std_logic;
  signal next_MUX_B_SEL_i_lockstep     : std_logic;
  signal next_ALU_OUTREG_EN_i_lockstep : std_logic;
  
  -- STAGE 4 CONTROL SIGNALS
  signal DRAM_WE_i_lockstep         : std_logic;
  signal LMD_LATCH_EN_i_lockstep    : std_logic;
  signal PC_LATCH_EN_i_lockstep     : std_logic;
  signal JUMP_EN_i_lockstep         : std_logic;
  signal next_DRAM_WE_i_lockstep         : std_logic;
  signal next_LMD_LATCH_EN_i_lockstep    : std_logic;
  signal next_PC_LATCH_EN_i_lockstep     : std_logic;
  signal next_JUMP_EN_i_lockstep         : std_logic;
  
  -- STAGE 5 CONTROL SIGNALS
  signal WB_MUX_SEL_i_lockstep  : std_logic;
  signal RF_WE_i_lockstep       : std_logic;
  signal next_WB_MUX_SEL_i_lockstep  : std_logic;
  signal next_RF_WE_i_lockstep       : std_logic;
  
  -- ALU OUT DEBUG SIGNAL
  signal ALU_OUT_lockstep  : std_logic_vector(IR_SIZE - 1 downto 0);
  
  signal ALU_OUT_delay     : std_logic_vector(IR_SIZE - 1 downto 0);
  signal nextALU_OUT_delay     : std_logic_vector(IR_SIZE - 1 downto 0);
begin -- DLX

  
  -- ***************************** DATAPATH LOCKSTEP INSTANTIATION ****************************

  DATAPATH_LOCKSTEP_Inst : component DATAPATH
  port map(
    -- Other Pins
    CLK             => Clk,
    nRst            => nRst,
    DP_to_DLX_PC    => PC_BUS_lockstep,
    DLX_PC_to_DP    => PC_lockstep,
    DLX_IR_to_DP    => IR_lockstep,
    DP_ALU_OPCODE   => ALU_OPCODE_i_lockstep,
    -- DRAM Connections
    DRAM_Addr       => DRAM_ADDR_lockstep,
    DRAM_DATA       => DRAM_DATA_lockstep,
    DRAM_Out        => DRAM_OUT_i_lockstep,
    -- STAGE 1
    IR_LATCH_EN     => IR_LATCH_EN_i_lockstep,
    NPC_LATCH_EN    => NPC_LATCH_EN_i_lockstep,
    -- STAGE 2
    RegA_LATCH_EN   => RegA_LATCH_EN_i_lockstep,
    SIGN_UNSIGN_EN  => SIGN_UNSIGN_EN_i_lockstep,
    RegIMM_LATCH_EN => RegIMM_LATCH_EN_i_lockstep,
    JAL_EN          => JAL_EN_i_lockstep,
    -- STAGE 3
    MUX_A_SEL       => MUX_A_SEL_i_lockstep,
    MUX_B_SEL       => MUX_B_SEL_i_lockstep,
    ALU_OUTREG_EN   => ALU_OUTREG_EN_i_lockstep,
    EQ_COND         => EQ_COND_i_lockstep,
    JMP             => JMP_i_lockstep,
    EQZ_NEQZ        => EQZ_NEQZ_i_lockstep,
    -- STAGE 4
    DRAM_WE         => DRAM_WE_i_lockstep,
    LMD_LATCH_EN    => LMD_LATCH_EN_i_lockstep,
    JUMP_EN         => PC_LATCH_EN_i_lockstep,
    PC_LATCH_EN     => JUMP_EN_i_lockstep,
    -- STAGE 5
    WB_MUX_SEL      => WB_MUX_SEL_i_lockstep,
    RF_WE           => RF_WE_i_lockstep,
    -- DEBUG:
    ALU_OUT         => ALU_OUT_lockstep
  );


  -- ********************************* DATAPATH INSTANTIATION *********************************

  DATAPATH_Inst : component DATAPATH
  port map(
    -- Other Pins
    CLK             => Clk,
    nRst            => nRst,
    DP_to_DLX_PC    => PC_BUS,
    DLX_PC_to_DP    => PC,
    DLX_IR_to_DP    => IR,
    DP_ALU_OPCODE   => ALU_OPCODE_i,
    -- DRAM Connections
    DRAM_Addr       => DRAM_ADDR_i,
    DRAM_DATA       => DRAM_DATAIN_i,
    DRAM_Out        => DRAM_OUT_i,
    -- STAGE 1
    IR_LATCH_EN     => IR_LATCH_EN_i,
    NPC_LATCH_EN    => NPC_LATCH_EN_i,
    -- STAGE 2
    RegA_LATCH_EN   => RegA_LATCH_EN_i,
    SIGN_UNSIGN_EN  => SIGN_UNSIGN_EN_i,
    RegIMM_LATCH_EN => RegIMM_LATCH_EN_i,
    JAL_EN          => JAL_EN_i,
    -- STAGE 3
    MUX_A_SEL       => MUX_A_SEL_i,
    MUX_B_SEL       => MUX_B_SEL_i,
    ALU_OUTREG_EN   => ALU_OUTREG_EN_i,
    EQ_COND         => EQ_COND_i,
    JMP             => JMP_i,
    EQZ_NEQZ        => EQZ_NEQZ_i,
    -- STAGE 4
    DRAM_WE         => DRAM_WE_i,
    LMD_LATCH_EN    => LMD_LATCH_EN_i,
    JUMP_EN         => JUMP_EN_i,
    PC_LATCH_EN     => PC_LATCH_EN_i,
    -- STAGE 5
    WB_MUX_SEL      => WB_MUX_SEL_i,
    RF_WE           => RF_WE_i,
    -- DEBUG:
    ALU_OUT         => ALU_OUT
  );

  -- purpose: Instruction Register Process
  -- type   : sequential
  -- inputs : Clk, nRst, IRam_DOut, IR_LATCH_EN_i
  -- outputs: IR_IN_i
  IR_P : process (Clk, nRst) is
  begin                -- process IR_P

    if (nRst = '0') then -- asynchronous reset (active low)
      IR <= (others => '0');
    elsif (Clk'event and Clk = '1') then -- rising clock edge
      if (IR_LATCH_EN_i = '1') then
        IR <= IRam_DOut;
      end if;
    end if;

  end process IR_P;

  -- purpose: Program Counter Process
  -- type   : sequential
  -- inputs : Clk, nRst, PC_BUS
  -- outputs: IRam_Addr
  PC_P : process (Clk, nRst) is
  begin                -- process PC_P

    if (nRst = '0') then -- asynchronous reset (active low)
      PC <= (others => '0');
    elsif (Clk'event and Clk = '1') then -- rising clock edge
      if (PC_LATCH_EN_i = '1') then
        PC <= PC_BUS;
      end if;
    end if;

  end process PC_P;

  -- ********************************* Control Unit Instantiation *********************************
  CU_I : component dlx_cu
    port map(
      Clk             => Clk,
      nRst            => nRst,
      IR_IN           => IRam_DOut,
      -- STAGE 1
      IR_LATCH_EN     => IR_LATCH_EN_i,
      NPC_LATCH_EN    => NPC_LATCH_EN_i,
      -- STAGE 2
      RegA_LATCH_EN   => RegA_LATCH_EN_i,
      SIGN_UNSIGN_EN  => SIGN_UNSIGN_EN_i,
      RegIMM_LATCH_EN => RegIMM_LATCH_EN_i,
      JAL_EN          => JAL_EN_i,
      -- STAGE 3
      MUXA_SEL        => MUX_A_SEL_i,
      MUXB_SEL        => MUX_B_SEL_i,
      ALU_OUTREG_EN   => ALU_OUTREG_EN_i,
      EQ_COND         => EQ_COND_i,
      JMP             => JMP_i,
      EQZ_NEQZ        => EQZ_NEQZ_i,
      ALU_OPCODE      => ALU_OPCODE_i,
      -- STAGE 4
      DRAM_WE         => DRAM_WE_i,
      LMD_LATCH_EN    => LMD_LATCH_EN_i,
      JUMP_EN         => JUMP_EN_i,
      PC_LATCH_EN     => PC_LATCH_EN_i,
      -- STAGE 5
      WB_MUX_SEL      => WB_MUX_SEL_i,
      RF_WE           => RF_WE_i
  );

  -- ********************************* Instruction RAM Instantiation *********************************

  PC_to_IRAM <= to_StdLogicVector(to_bitvector(PC) srl 2); -- "srl" is "Shift Right Logical". Two shifts right is same as dividing "PC" by '4'. Must be done since IRAM is byte-addressable and not 4-byte addressable.

  IRAM_I : component IRAM
    port map(
      nRst => nRst,
      Addr => PC_to_IRAM,
      Dout => IRam_DOut
  );

  -- ********************************* Data RAM Instantiation *********************************

  DRAM_I : component DRAM
    port map(
      nRst    => nRst,
      DRAM_WE => DRAM_WE_muxed,
      DRAM_RE => DRAM_RE_muxed,
      DataIN  => DRAM_DATAIN_muxed,
      ADDR    => DRAM_ADDR_muxed,
      Dout    => DLX_DRAM_Out -- DLX Output
  );

  -- Inputs need to be MUXed to be driven by Verification environment.
  MUX_WE : component NBit_2to1MUX
    generic map(N => 1)
    port map(
      A(0) => DRAM_WE_i,
      B(0) => DLX_DRAM_WE_in,
      S    => DLX_VERIF_MODE,
      Y(0) => DRAM_WE_muxed
  );

  MUX_RE : component NBit_2to1MUX
    generic map(N => 1)
    port map(
      A(0) => LMD_LATCH_EN_i,
      B(0) => DLX_DRAM_RE_in,
      S    => DLX_VERIF_MODE,
      Y(0) => DRAM_RE_muxed
    );

  MUX_DataIN : component NBit_2to1MUX
    generic map(N => DRAM_SIZE)
    port map(
      A => DRAM_DATAIN_i,
      B => DLX_DRAM_DATAIN_in,
      S => DLX_VERIF_MODE,
      Y => DRAM_DATAIN_muxed
    );

  MUX_ADDR : component NBit_2to1MUX
    generic map(N => DRAM_SIZE)
    port map(
      A => DRAM_ADDR_i,
      B => DLX_DRAM_ADDR_in,
      S => DLX_VERIF_MODE,
      Y => DRAM_ADDR_muxed
    );
    -- FIXME: Not needed? 
    -- Ouput needs to be propagated to top level DLX in order to be checked aginst Golden Model.
    -- MUX_OUT : component NBit_2to1MUX
    --   generic map (N => DRAM_SIZE)
    --   port map (
    --     A => DRAM_OUT_i,
    --     B => DRAM_OUT_verif,
    --     S => DLX_VERIF_MODE,
    --     Y => DRAM_OUT_muxed
    --   );

  -- **************************************** LOCKSTEP ****************************************
  -- MismMatch Flag
  process ( PC_BUS_lockstep, DRAM_ADDR_lockstep, DRAM_DATA_lockstep, ALU_OUT_lockstep, 
            PC_BUS_delay, DRAM_ADDR_i_delay, DRAM_DATAIN_i_delay, ALU_OUT_delay)
  begin
    if (PC_BUS_delay /= PC_BUS_lockstep) or (DRAM_ADDR_i_delay /= DRAM_ADDR_lockstep) or (DRAM_DATAIN_i_delay /= DRAM_DATA_lockstep) or (ALU_OUT_delay /= ALU_OUT_lockstep) then
        MismatchFlag_out <= '1';
    else
        MismatchFlag_out <= '0';
    end if;
  end process;

  -- Delay input into the lockstep 
  process ( IR, PC, IR_LATCH_EN_i, NPC_LATCH_EN_i, 
            JAL_EN_i, RegA_LATCH_EN_i, SIGN_UNSIGN_EN_i, RegIMM_LATCH_EN_i, EQ_COND_i,
            JMP_i, EQZ_NEQZ_i, ALU_OPCODE_i, MUX_A_SEL_i, MUX_B_SEL_i, ALU_OUTREG_EN_i, 
            DRAM_WE_i, LMD_LATCH_EN_i, PC_LATCH_EN_i, JUMP_EN_i, WB_MUX_SEL_i, RF_WE_i)
  begin
    next_IR_lockstep <= IR;
    next_PC_lockstep <= PC;

    next_IR_LATCH_EN_i_lockstep   <= IR_LATCH_EN_i;
    next_NPC_LATCH_EN_i_lockstep  <= NPC_LATCH_EN_i;

    next_JAL_EN_i_lockstep          <= JAL_EN_i;
    next_RegA_LATCH_EN_i_lockstep   <= RegA_LATCH_EN_i;
    next_SIGN_UNSIGN_EN_i_lockstep  <= SIGN_UNSIGN_EN_i;
    next_RegIMM_LATCH_EN_i_lockstep <= RegIMM_LATCH_EN_i;

    next_EQ_COND_i_lockstep       <= EQ_COND_i;
    next_JMP_i_lockstep           <= JMP_i;
    next_EQZ_NEQZ_i_lockstep      <= EQZ_NEQZ_i;
    next_ALU_OPCODE_i_lockstep    <= ALU_OPCODE_i;
    next_MUX_A_SEL_i_lockstep     <= MUX_A_SEL_i;
    next_MUX_B_SEL_i_lockstep     <= MUX_B_SEL_i;
    next_ALU_OUTREG_EN_i_lockstep <= ALU_OUTREG_EN_i;

    next_DRAM_WE_i_lockstep       <= DRAM_WE_i;
    next_LMD_LATCH_EN_i_lockstep  <= LMD_LATCH_EN_i;
    next_PC_LATCH_EN_i_lockstep   <= PC_LATCH_EN_i;
    next_JUMP_EN_i_lockstep       <= JUMP_EN_i;

    next_WB_MUX_SEL_i_lockstep    <= WB_MUX_SEL_i;
    next_RF_WE_i_lockstep         <= RF_WE_i;
  end process;

  process (Clk, nRst)
  begin
    if (nRst = '1') then
      if(rising_edge(Clk)) then
        IR_lockstep <= next_IR_lockstep;
        PC_lockstep <= next_PC_lockstep;

        IR_LATCH_EN_i_lockstep  <= next_IR_LATCH_EN_i_lockstep;
        NPC_LATCH_EN_i_lockstep <= next_NPC_LATCH_EN_i_lockstep;

        JAL_EN_i_lockstep           <= next_JAL_EN_i_lockstep;
        RegA_LATCH_EN_i_lockstep    <= next_RegA_LATCH_EN_i_lockstep;
        SIGN_UNSIGN_EN_i_lockstep   <= next_SIGN_UNSIGN_EN_i_lockstep;
        RegIMM_LATCH_EN_i_lockstep  <= next_RegIMM_LATCH_EN_i_lockstep;

        EQ_COND_i_lockstep        <= next_EQ_COND_i_lockstep;
        JMP_i_lockstep            <= next_JMP_i_lockstep;
        EQZ_NEQZ_i_lockstep       <= next_EQZ_NEQZ_i_lockstep;
        ALU_OPCODE_i_lockstep     <= next_ALU_OPCODE_i_lockstep;
        MUX_A_SEL_i_lockstep      <= next_MUX_A_SEL_i_lockstep;
        MUX_B_SEL_i_lockstep      <= next_MUX_B_SEL_i_lockstep;
        ALU_OUTREG_EN_i_lockstep  <= next_ALU_OUTREG_EN_i_lockstep;

        DRAM_WE_i_lockstep        <= next_DRAM_WE_i_lockstep;
        LMD_LATCH_EN_i_lockstep   <= next_LMD_LATCH_EN_i_lockstep;
        PC_LATCH_EN_i_lockstep    <= next_PC_LATCH_EN_i_lockstep;
        JUMP_EN_i_lockstep        <= next_JUMP_EN_i_lockstep;

        WB_MUX_SEL_i_lockstep     <= next_WB_MUX_SEL_i_lockstep;
        RF_WE_i_lockstep          <= next_RF_WE_i_lockstep;
      end if;
    elsif (nRst = '0') then
      -- IR_lockstep <= next_IR_lockstep;
      -- PC_lockstep <= next_PC_lockstep;

      -- IR_LATCH_EN_i_lockstep  <= next_IR_LATCH_EN_i_lockstep;
      -- NPC_LATCH_EN_i_lockstep <= next_NPC_LATCH_EN_i_lockstep;

      JAL_EN_i_lockstep           <= '0';
      RegA_LATCH_EN_i_lockstep    <= '0';
      SIGN_UNSIGN_EN_i_lockstep   <= '0';
      RegIMM_LATCH_EN_i_lockstep  <= '0';

      EQ_COND_i_lockstep        <= '0';
      JMP_i_lockstep            <= '0';
      EQZ_NEQZ_i_lockstep       <= '0';
      -- ALU_OPCODE_i_lockstep     <= next_ALU_OPCODE_i_lockstep;
      MUX_A_SEL_i_lockstep      <= '0';
      MUX_B_SEL_i_lockstep      <= '0';
      ALU_OUTREG_EN_i_lockstep  <= '0';

      DRAM_WE_i_lockstep        <= '0';
      LMD_LATCH_EN_i_lockstep   <= '0';
      PC_LATCH_EN_i_lockstep    <= '0';
      JUMP_EN_i_lockstep        <= '0';

      WB_MUX_SEL_i_lockstep     <= '0';
      RF_WE_i_lockstep          <= '0';
    end if;
  end process;

  -- Delay output of the original
  process(DRAM_ADDR_i, DRAM_DATAIN_i, PC_BUS, ALU_OUT)
  begin
    nextDRAM_ADDR_i_delay   <= DRAM_ADDR_i;
    nextDRAM_DATAIN_i_delay <= DRAM_DATAIN_i;
    nextPC_BUS_delay        <= PC_BUS;
    nextALU_OUT_delay       <= ALU_OUT;
  end process;

  process(Clk, nRst)
  begin
    if(nRst = '1') then
      if(rising_edge(Clk)) then
        PC_BUS_delay        <= nextPC_BUS_delay;
        DRAM_ADDR_i_delay   <= nextDRAM_ADDR_i_delay;
        DRAM_DATAIN_i_delay <= nextDRAM_DATAIN_i_delay;
        ALU_OUT_delay       <= nextALU_OUT_delay;
      end if;
    elsif(nRst = '0') then
      -- TODO: reset state???
    end if;
  end process;
end architecture dlx_rtl;