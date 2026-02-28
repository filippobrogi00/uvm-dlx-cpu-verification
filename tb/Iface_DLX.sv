


// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.
`timescale 1ns / 1ns

`include "pkg_constants.svh"
import pkg_const::*;

/**
 * DUV interface for accessing/driving input/output DUV signals.
 */
interface Iface_DLX #(
    parameter int IR_SIZE = 32,
    parameter int PC_SIZE = 32
) (
`ifdef FAULT_INJECTION_CAMPAIGN
    output wire logic mismatchFlag,
`endif
    input wire logic Clk,
    input wire logic nRst  // active low
);

  //   entity DLX is
  //   generic (
  //     IR_SIZE : integer := 32; -- Instruction Register Size
  //     PC_SIZE : integer := 32  -- Program Counter Size
  //   );
  //   port (
  //     Clk                : in std_logic;
  //     nRst               : in std_logic; -- Active Low
  //   );
  // end entity DLX;

  /************
  *  MODPORTS *
  *************/
  modport DUV(
        // Testbench inputs as seen by DUT
`ifdef FAULT_INJECTION_CAMPAIGN
        input Clk, nRst,
        output mismatchFlag
`else
        input Clk, nRst
`endif
  );

endinterface : Iface_DLX

/**
 * Probe interface used to access the internal IR signal.
 */
interface Iface_Probe_IR (
    input wire instr_t IR
);

endinterface : Iface_Probe_IR

/**
 * Probe interface used to access DUV's internal IRAM memory.
 */
interface Iface_Probe_IRAM (
    input wire iram_mem_t IRAM_mem,
    input wire logic      FIRMWARE_LOADED
);

endinterface : Iface_Probe_IRAM


/**
 * Probe inteface used to access DUV's internal DRAM memory.
 */
interface Iface_Probe_DRAM (
    input wire dram_mem_t DRAM_mem
);

endinterface : Iface_Probe_DRAM

