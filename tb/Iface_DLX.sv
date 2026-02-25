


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
  //   );
  // end entity DLX;


  /************
  *  MODPORTS *
  *************/
  modport DUV(input Clk, nRst);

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
 * Probe interface used to access DUV's internal IRAM memory.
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


/**
 * Probe inteface used to access DUV's internal DRAM memory.
 */
interface Iface_Probe_DRAM (
    input dram_mem_t _DRAM_mem
);

  dram_mem_t DRAM_mem;

  assign DRAM_mem = _DRAM_mem;

endinterface : Iface_Probe_DRAM

