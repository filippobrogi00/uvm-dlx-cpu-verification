// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_DRIVER_SVH
`define CLASS_DLX_DRIVER_SVH

/**
 * DRIVER:
  * Receives random test program from Sequencer and overrides CPU's IRAM
  * to fill it with it.
  * Signals the top level module to start loading the test program
  * into the CPU's Instruction Memory.
 */

`include "uvm_macros.svh"
import uvm_pkg::*;

class Class_DLX_Driver extends uvm_driver #(Class_DLX_BaseSeqItem);

  // coverage off bcs
  `uvm_component_utils(Class_DLX_Driver)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_Driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  /* CLASS MEMBERS */

  // DUV Virtual interface handle
  virtual Iface_DLX #(
      .PC_SIZE(PC_SIZE),
      .IR_SIZE(IR_SIZE)
  ) dlx_dut_iface;
  virtual Iface_Probe_IRAM dlx_iram_iface;

  // Counter for filling IRAM locations.
  int unsigned current_iram_loc = 0;

  // Event for global reset synchronization.
  uvm_event event_random_program_loaded;

  // Program size
  int unsigned program_size;

  /*
  * BUILD PHASE : Check dlx_dut_iface DB variable exists
  * */
  // NOTE:
  // Function because does not consume simulation time
  // Virtual because subclasses may overload it again
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // coverage off b

    // Get virtual DUV interface handle from DB
    if (!uvm_config_db#(virtual Iface_DLX #(
            .PC_SIZE(PC_SIZE),
            .IR_SIZE(IR_SIZE)
        ))::get(
            this, "", "dlx_dut_iface", dlx_dut_iface
        )) begin
      `uvm_fatal("[DRIVER]", "Could not get handle to DUV interface!")
    end

    // Get IRAM interface handle from DB
    if (!uvm_config_db#(virtual Iface_Probe_IRAM)::get(
            this, "", "dlx_iram_iface", dlx_iram_iface
        )) begin
      `uvm_fatal("[DRIVER]", "Could not get handle to IRAM interface!")
    end

    // Get program_size var from DB
    if (!uvm_config_db#(int unsigned)::get(this, "", "PROGRAM_SIZE", program_size)) begin
      `uvm_fatal("[DRIVER]", "Could not get PROGRAM_SIZE variabile from UVM DB!")
    end

    // Get event from UVM DB
    if (!uvm_config_db#(uvm_event)::get(
            this, "", "event_random_program_loaded", event_random_program_loaded
        )) begin
      `uvm_error("[MONITOR]",
                 "Could not retreive \"event_random_program_loaded\" event from UVM DB!")
    end

    // coverage on b

  endfunction : build_phase

  /*
  * RUN PHASE : Drive DUV interface signals according to the current
  * Transaction-Level Object sent by Sequencer
  * */
  // NOTE:
  // Task because consumes simulation time!
  // Virtual because subclasses may overload it again
  virtual task run_phase(uvm_phase phase);
    // Transaction Object used to store (current) data sent from Sequencer
    Class_DLX_BaseSeqItem current_instruction;

`ifdef FAULT_INJECTION_CAMPAIGN
    // Get current fault from UVM DB variable
    string current_fault;
    int    current_inj_value;
    uvm_config_db#(string)::get(this, "", "current_fault", current_fault);
    uvm_config_db#(int)::get(this, "", "current_inj_value", current_inj_value);
    uvm_hdl_force(current_fault, current_inj_value);
    `uvm_info("BLUE", $sformatf(
              "Injected fault stuck-at-%0d on %s", current_inj_value, current_fault), "UVM_MEDIUM");
`endif  // FAULT_INJECTION_CAMPAIGN

    super.run_phase(phase);

    // Before starting to overwrite the firmware, wait for
    // the original program-loading process to be fully complete.
    @(dlx_iram_iface.FIRMWARE_LOADED == 1);

    `uvm_info("GREEN", "############ ASSEMBLY PROGRAM: ############", UVM_MEDIUM);
    `uvm_info("BLUE", "Address\tContent\tInstruction", UVM_NONE);

    // Store program with additional DLX_CPU_NUMREGS STORE instructions at the end.
    for (
        current_iram_loc = 0;
        current_iram_loc < program_size - 1 + DLX_CPU_NUMREGS;
        current_iram_loc++
    ) begin
      // forever begin

      // Get next random instruction item from Sequencer
      seq_item_port.get_next_item(current_instruction);

      /* Load currently generated instruction into the location */
      // FIXME: If not working, use force + release
      // (maybe release after the whole program has been executed).
      dlx_iram_iface.IRAM_mem[current_iram_loc] = current_instruction.random_instruction.bits;

      /* Output to terminal the currently generated line, both as hexadecimal and mnemonic */
      `uvm_info("BLUE", $sformatf(
                "0x%0x\t%0x\t%s",
                current_iram_loc * 4,
                current_instruction.random_instruction,
                translate_instr_to_mnemonic(
                    current_instruction.random_instruction
                )
                ), UVM_MEDIUM);

      // Tell the sequencer that driver has finished driving current item
      seq_item_port.item_done();

    end  // forever begin

`ifdef FAULT_INJECTION_CAMPAIGN
    uvm_hdl_release(current_fault);
`endif  // FAULT_INJECTION_CAMPAIGN

    /**
   * When program overwrite is finished, signal top testbench process
   * to de-assert reset signal to start simulating.
   */
    event_random_program_loaded.trigger();

  endtask : run_phase
endclass



`endif  // CLASS_DLX_DRIVER_SVH
