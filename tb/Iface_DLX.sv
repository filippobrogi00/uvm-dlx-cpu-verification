


// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.
`timescale 1ns / 1ns

`include "pkg_constants.svh"
import pkg_const::*;

// DUV Interface
interface Iface_DLX #(
    parameter int IR_SIZE = 32,
    parameter int PC_SIZE = 32
) (
    input logic Clk,
    input logic nRst  // active low
);

  //   entity DLX is
  //   generic (
  //     IR_SIZE : integer := 32; -- Instruction Register Size
  //     PC_SIZE : integer := 32  -- Program Counter Size
  //   );
  //   port (
  //     Clk                : in std_logic;
  //     nRst               : in std_logic; -- Active Low
  //     -- /* VERIFICATION SIGNALS */
  //     -- "Verification Mode", 1 when DRAM is driven by verification environment
  //     DLX_VERIF_MODE     : in std_logic;
  //     -- IRAM inputs driven by the verification environment
  //     DLX_DRAM_WE_in     : in std_logic;
  //     DLX_DRAM_RE_in     : in std_logic;
  //     DLX_DRAM_ADDR_in   : in std_logic_vector(DRAM_SIZE - 1 downto 0);
  //     DLX_DRAM_DATAIN_in : in std_logic_vector(DRAM_SIZE - 1 downto 0);
  //     -- IRAM Output
  //     -- WARN: If there is no read operation currently being performed,
  //     -- the output is referred to the most recently performed read operation.
  //     DLX_DRAM_Out       : out std_logic_vector(DRAM_SIZE - 1 downto 0)
  //   );
  // end entity DLX;

  /***********
  *  INPUTS  *
  ************/
  // NOTE: PC and IR accessed using VHDL 2008 feature.
  // Signals below are still needed in order not to double-drive any wires.
  logic                 DLX_VERIF_MODE;
  logic                 DLX_DRAM_WE_in;
  logic                 DLX_DRAM_RE_in;
  logic [DRAM_SIZE-1:0] DLX_DRAM_ADDR_in;
  logic [DRAM_SIZE-1:0] DLX_DRAM_DATAIN_in;

  /***********
  *  OUTPUTS *
  ************/
  logic [DRAM_SIZE-1:0] DLX_DRAM_Out;

  /************
  *  MODPORTS *
  *************/
  modport DUV(
      input
      // General inputs
      Clk, nRst,
      // Testbench inputs as seen by DUV
      DLX_VERIF_MODE, DLX_DRAM_WE_in, DLX_DRAM_RE_in, DLX_DRAM_ADDR_in, DLX_DRAM_DATAIN_in,

      // Testbench outputs as seen by DUV
      output DLX_DRAM_Out
  );

  // Clocking block for timing synchronization
  clocking ClockingBlock_DLX @(posedge Clk);
    /* (TB) INPUTS: TB <- DUV */
    // NOTE: TB's result (CW) signals are sampled at (posedge clk + 1ns)
    input #(1) DLX_DRAM_Out;

    /* (TB) OUTPUTS: TB -> DUV */
    // NOTE: Drive DUV's inputs at (posedge clk - 1ns)
    output #(-1) DLX_VERIF_MODE, DLX_DRAM_WE_in, DLX_DRAM_RE_in, DLX_DRAM_ADDR_in, DLX_DRAM_DATAIN_in;
  endclocking

endinterface : Iface_DLX


/**
 * Probe interface used to access DUV internal signals PC and IR.
 */
interface Iface_Probe_PCIR #(
    parameter int PC_SIZE = 32,
    parameter int IR_SIZE = 32
) (
    input logic [PC_SIZE-1:0] _PC,
    input logic [IR_SIZE-1:0] _IR
);

  logic [PC_SIZE-1:0] PC;
  logic [PC_SIZE-1:0] IR;

  assign PC = _PC;
  assign IR = _IR;

endinterface : Iface_Probe_PCIR

/**
 * Probe interface used to access DUV's internal IRAM.
 */
interface Iface_Probe_IRAM (
    input iram_mem_t _IRAM_mem,
    input logic      _FIRMWARE_LOADED
);

  iram_mem_t IRAM_mem;
  logic      FIRMWARE_LOADED;

  assign IRAM_mem        = _IRAM_mem;
  assign FIRMWARE_LOADED = _FIRMWARE_LOADED;

endinterface : Iface_Probe_IRAM

