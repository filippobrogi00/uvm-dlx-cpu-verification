library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.myTypes.all;

entity DLX_lockstep_TB is
end entity DLX_lockstep_TB;

architecture tb of DLX_lockstep_TB is

  ----------------------------------------------------------------------------
  -- DUT Component Declaration
  ----------------------------------------------------------------------------
  component DLX_lockstep is
    generic (
      IR_SIZE : integer := 32;
      PC_SIZE : integer := 32
    );
    port (
      Clk              : in  std_logic;
      nRst             : in  std_logic;
      MismatchFlag_out : out std_logic
    );
  end component DLX_lockstep;

  ----------------------------------------------------------------------------
  -- Clock and Reset
  ----------------------------------------------------------------------------
  constant CLK_PERIOD : time := 10 ns;

  signal Clk              : std_logic := '0';
  signal nRst             : std_logic := '0';

  ----------------------------------------------------------------------------
  -- DUT Outputs (waveform-friendly naming)
  ----------------------------------------------------------------------------
  signal MismatchFlag     : std_logic;  -- alias for DUT MismatchFlag_out

  ----------------------------------------------------------------------------
  -- Testbench Control
  ----------------------------------------------------------------------------
  signal tb_phase         : string(1 to 20) := "RESET               "; -- waveform label
  signal sim_done         : boolean := false;

begin

  ----------------------------------------------------------------------------
  -- Clock Generation
  ----------------------------------------------------------------------------
  CLK_GEN : process is
  begin
    while not sim_done loop
      Clk <= '0';
      wait for CLK_PERIOD / 2;
      Clk <= '1';
      wait for CLK_PERIOD / 2;
    end loop;
    wait;
  end process CLK_GEN;

  ----------------------------------------------------------------------------
  -- DUT Instantiation
  ----------------------------------------------------------------------------
  DUT : component DLX_lockstep
    generic map(
      IR_SIZE => 32,
      PC_SIZE => 32
    )
    port map(
      Clk              => Clk,
      nRst             => nRst,
      MismatchFlag_out => MismatchFlag
    );

  ----------------------------------------------------------------------------
  -- PHASE 1 — RESET + Normal Operation
  --   Assert reset, release it, let the pipeline fill for several cycles.
  --   MismatchFlag must stay LOW throughout.
  ----------------------------------------------------------------------------
  PHASE1_NORMAL : process is
    variable errors : integer := 0;
  begin

    -- ---- Apply reset -------------------------------------------------------
    tb_phase    <= "RESET               ";
    nRst        <= '0';

    -- Hold reset for 4 clock cycles
    for i in 1 to 4 loop
      wait until rising_edge(Clk);
    end loop;

    -- ---- Release reset -----------------------------------------------------
    nRst     <= '1';
    tb_phase <= "NORMAL_OPERATION    ";

    report "=== PHASE 1: Normal operation started ===" severity note;

    -- Let the pipeline run for 40 cycles (enough to fill all 5 stages and
    -- exercise several instructions from IRAM).
    for i in 1 to 40 loop
      wait until rising_edge(Clk);
      wait for 1 ns; -- small delta so MismatchFlag has settled

      -- Self-check: flag must be LOW during normal operation
      if MismatchFlag = '1' then
        errors := errors + 1;
        report "PHASE 1 ERROR at cycle " & integer'image(i) &
               ": MismatchFlag unexpectedly HIGH during normal operation"
               severity error;
      end if;
    end loop;

    if errors = 0 then
      report "PHASE 1 PASS: MismatchFlag stayed LOW for all 40 normal cycles"
             severity note;
    else
      report "PHASE 1 FAIL: " & integer'image(errors) &
             " unexpected mismatch(es) during normal operation"
             severity error;
    end if;

    wait; -- hand off to PHASE2 process via shared Clk
  end process PHASE1_NORMAL;

end architecture tb;
