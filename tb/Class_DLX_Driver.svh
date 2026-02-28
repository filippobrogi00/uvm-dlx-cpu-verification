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


// Import UVM macros
`include "uvm_macros.svh"
import uvm_pkg::*;

// Import package
`include "pkg_constants.svh"
import pkg_const::*;

class Class_DLX_Driver extends uvm_driver #(Class_DLX_BaseSeqItem);

  // coverage off bcs
  `uvm_component_utils(Class_DLX_Driver)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_Driver", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  /* CLASS MEMBERS */

  // IRAM Virtual interface handle
  // NOTE: Does not need DLX interface since its only purpose is
  // to overwrite IRAM contents with the current random program.
  virtual Iface_Probe_IRAM dlx_iram_iface;
  virtual Iface_Probe_IR dlx_ir_iface;

  // Counter for filling IRAM locations.
  int unsigned current_iram_loc = 0;

  // Event for signaling that the current program (Sequence) has been loaded.
  uvm_event event_random_program_loaded;

  // Event for signaling that the DUV has finished executing the currently loaded program.
  uvm_event event_program_finished_execution;

  // Global C Model CPU handle
  chandle global_handle;

  /*
  * BUILD PHASE : Check dlx_dut_iface DB variable exists
  * */
  // NOTE:
  // Function because does not consume simulation time
  // Virtual because subclasses may overload it again
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // coverage off b

    // Get IRAM interface handle from DB
    if (!uvm_config_db#(virtual Iface_Probe_IRAM)::get(
            this, "", "dlx_iram_iface", dlx_iram_iface
        )) begin
      `uvm_fatal("[DRIVER]", "Could not get handle to IRAM interface!")
    end

    // Get events from UVM DB
    if (!uvm_config_db#(uvm_event)::get(
            this, "", "event_random_program_loaded", event_random_program_loaded
        )) begin
      `uvm_fatal("[DRIVER]",
                 "Could not retreive \"event_random_program_loaded\" event from UVM DB!")
    end

    // Get "event_program_finished_execution" event from UVM DB
    if (!uvm_config_db#(uvm_event)::get(
            this, "", "event_program_finished_execution", event_program_finished_execution
        )) begin
      `uvm_fatal("[DRIVER]",
                 "Could not retreive \"event_program_finished_execution\" event from UVM DB!")
    end

    // Get IR probe interface from UVM DB
    if (!uvm_config_db#(virtual Iface_Probe_IR)::get(this, "", "dlx_ir_iface", dlx_ir_iface)) begin
      `uvm_fatal("[DRIVER]", "Could not retreive IR probe interface from UVM DB!")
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

    // Reset IRAM location on each subsequent started Sequence.
    current_iram_loc = 0;

    /* Store program with additional DLX_RF_NUMREGS STORE instructions at the end. */
    forever begin
      // DEBUG:
      logic        [31:0] readback;
      int unsigned        golden_model_instr_bits;

      // Get global handle from UVM DB
      if (!uvm_config_db#(chandle)::get(this, "", "global_handle", global_handle)) begin
        `uvm_fatal("[DRIVER]", "Could not get \"global_handle\" from UVM DB!")
      end

      // Get next random instruction item from Sequencer
      seq_item_port.get_next_item(current_instruction);

      /* Load currently generated instruction into the location, and
         load the same instruction also into the C Model's IRAM. */
      // FIXME: If not working, use force + release
      // (maybe release after the whole program has been executed).
      // dlx_iram_iface.IRAM_mem[current_iram_loc] = current_instruction.random_instruction.bits;
      // uvm_hdl_deposit($sformatf(dlx_iram_iface.IRAM_mem[current_iram_loc]),
      //                 current_instruction.random_instruction.bits);

      // DUV Load
      if (!uvm_hdl_deposit(
              $sformatf(
                  "/Module_topTestbench/dlx_toplevel/DLX_inst/IRAM_I/IRAM_mem(%0d)",
                  current_iram_loc
              ),
              current_instruction.random_instruction.bits
          )) begin
        `uvm_fatal("[DRIVER]", $sformatf("Failed to deposit IRAM_mem(%0d)", current_iram_loc))
      end

      // Golden Model load
      $cast(golden_model_instr_bits, current_instruction.random_instruction.bits);
      cpu_load_instr(global_handle, current_iram_loc, golden_model_instr_bits);

      // DEBUG:
      // `uvm_info("RED", $sformatf(
      //           "[DRIVER] CURRENT INSTR PACKET CONTAINS: %s",
      //           get_instr_mnemonic(
      //               current_instruction.random_instruction
      //           )
      //           ), UVM_MEDIUM)

      // // DEBUG: Read back to verify deposit worked
      // // Check able to read
      // if (!uvm_hdl_read(
      //         $sformatf(
      //             "/Module_topTestbench/dlx_toplevel/DLX_inst/IRAM_I/IRAM_mem(%0d)",
      //             current_iram_loc
      //         ),
      //         readback
      //     )) begin
      //   `uvm_info("RED", $sformatf("[DRIVER] Failed to read back IRAM_mem(%0d)", current_iram_loc),
      //             UVM_MEDIUM)
      // end else begin
      //   `uvm_info("GREEN", $sformatf("[DRIVER] CORRECTLY read back IRAM_mem(%0d)", current_iram_loc
      //             ), UVM_MEDIUM)
      // end
      // // Check correctt value
      // if (readback !== current_instruction.random_instruction.bits) begin
      //   `uvm_info("RED", $sformatf(
      //                        "[DRIVER] MISMATCH at IRAM_mem(%0d): wrote 0x%08h, read back 0x%08h",
      //                        current_iram_loc, current_instruction.random_instruction.bits,
      //                        readback), UVM_MEDIUM)
      // end else begin
      //   `uvm_info("GREEN", $sformatf(
      //             "[DRIVER] Verified IRAM_mem(%0d) = 0x%08h ✓", current_iram_loc, readback),
      //             UVM_MEDIUM)
      // end

      /* Output to terminal the currently generated line, both as hexadecimal and mnemonic */
      print_iram_location_data(dlx_iram_iface.IRAM_mem, current_iram_loc);

      // If program has been completely loaded into memory (last location reached):
      if (current_iram_loc == IRAM_DEPTH - 1) begin
        `uvm_info("RED", "[DRIVER] DEBUG: TRIGGERED EVENT", UVM_MEDIUM)
        // Reset IRAM location for next program loading
        current_iram_loc = 0;

        // Tell the sequencer that driver has finished driving current item
        // NOTE: Must be called before waiting on the event, otherwise deadlock!
        seq_item_port.item_done();

        // Signal that current program has been loaded
        `uvm_info("RED", "DRIVER LOADED PROGRAM", UVM_MEDIUM)
        event_random_program_loaded.trigger();


        /* DEBUG: After loading print the entire IRAM */
        print_iram(dlx_iram_iface.IRAM_mem);

        // Before loading the next program, wait for the DUV to finish executing the current one
        // `uvm_info("RED", "DRIVER WAITING FOR PROGRAM TO EXECUTE", UVM_MEDIUM)
        // event_program_finished_execution.wait_ptrigger();

        // When finished, release every value before forcing them again
        // for (int j = 0; j < IRAM_DEPTH - 1; j++) begin
        //   uvm_hdl_release(string'(dlx_iram_iface.IRAM_mem[j]));
        // end

        // Reset both signals for next iteration
        // event_random_program_loaded.reset();
        // event_program_finished_execution.reset();

      end else begin
        // If not, continue filling the memory
        current_iram_loc++;

        // Tell the sequencer that driver has finished driving current item
        seq_item_port.item_done();

      end

    end  // forever begin

`ifdef FAULT_INJECTION_CAMPAIGN
    uvm_hdl_release(current_fault);
`endif  // FAULT_INJECTION_CAMPAIGN


  endtask : run_phase
endclass



`endif  // CLASS_DLX_DRIVER_SVH
