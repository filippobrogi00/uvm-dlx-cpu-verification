// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_SCOREBOARD_SVH
`define CLASS_DLX_SCOREBOARD_SVH

`include "pkg_golden.svh"
import pkg_goldenmodel::*;

/**
* SCOREBOARD :
  * Checks functionality of DUV
  * Receives Transaction-Level Objects via Analysis Port
  * Also implements Assertions so that it can compare the received
  * data items from the Monitor with the "golden model".
* */
class Class_DLX_Scoreboard extends uvm_scoreboard;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Scoreboard)
  // coverage on bcs

  /* Scoreboard class variables */
  int error;
  virtual Iface_Probe_DRAM dlx_dram_iface;

`ifdef FAULT_INJECTION_CAMPAIGN
  string injected_fault;
  int injected_value;
`endif  // FAULT_INJECTION_CAMPAIGN

  // Constructor
  function new(string name = "Class_DLX_Scoreboard", uvm_component parent = null);
    super.new(name, parent);
    error = 0;

`ifdef FAULT_INJECTION_CAMPAIGN
    // Get current fault line and injected value from UVM DB variables set by top level
    uvm_config_db#(string)::get(this, "", "current_fault", injected_fault);
    uvm_config_db#(int)::get(this, "", "current_inj_value", injected_value);
`endif  // FAULT_INJECTION_CAMPAIGN
  endfunction

  // Analysis Port to receive data objects from other TB components
  uvm_analysis_imp #(Class_DLX_BaseSeqItem, Class_DLX_Scoreboard) analysis_port_imp;

  /*
  * BUILD PHASE: Create instance of Analysis Port
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Get DRAM virtual interface handle
    if (!uvm_config_db#(virtual Iface_Probe_DRAM)::get(
            this, "", "dlx_dram_iface", dlx_dram_iface
        )) begin
      `uvm_error("Scoreboard", "Could not get handle to DRAM interface!")
    end

    // Instance the Analysis Port
    analysis_port_imp = new("analysis_port_imp", this);
  endfunction : build_phase


  /*
  * WRITE FUNCTION :
    * Monitor sends via Analysis Port a STORE instruction.
    * Scoreboard checks if DUV's STORE result matches with that of the
    * golden C model.
  * */
  virtual function void write(Class_DLX_BaseSeqItem current_instr_packet);

    /* Get DUVs' STORE address and value from the DUV's DRAM memory*/
    reg_field_t DUV_store_addr = current_instr_packet.random_instruction.itype.rs1;
    register_packed_t DUV_store_value = register_packed_t
'(dlx_dram_iface.DRAM_mem[DUV_store_addr]);  // cast from VHDL unpacked to SV packed type

    /* Get C Model STORE address and value */
    reg_field_t GOLDEN_store_addr = cpu_get_mem_access_addr(global_handle);
    register_packed_t GOLDEN_store_value = register_packed_t'(cpu_get_mem_access_data(
        global_handle
    ));


`ifdef FAULT_INJECTION_CAMPAIGN
    // TODO:
`else

`endif

    /*************************************************
    * Compare Expected vs DUV (compare NBITS fields) *
    **************************************************/
    // Print current item with type of class
    `uvm_info("GREEN", $sformatf("Current item: %s", current_instr_packet.get_name()), UVM_MEDIUM)
    current_instr_packet.print();

    // Compare STORE Address
    assert (DUV_store_addr ==? GOLDEN_store_addr) begin
      // coverage off b
      `uvm_info("GREEN", "Address OK!", UVM_MEDIUM);
      // coverage on b
    end else begin
      // coverage off b
      error++;
      `uvm_info("RED", $sformatf(
                "Address mismatch: expected 0x%0h, got 0x%0h", GOLDEN_store_addr, DUV_store_addr),
                UVM_MEDIUM);
      // coverage on b
    end

    // Compare STOREd value
    assert (DUV_store_value ==? GOLDEN_store_value) begin
      // coverage off b
      `uvm_info("GREEN", "Value OK!", UVM_MEDIUM);
      // coverage on b
    end else begin
      // coverage off b
      error++;
      `uvm_info("RED", $sformatf(
                "Value mismatch: expected 0x%0h, got 0x%0h", GOLDEN_store_value, DUV_store_value),
                UVM_MEDIUM);
      // coverage on b
    end

  endfunction : write


  /**
   * REPORT PHASE:
   *  Update error count after simulation cycle, and, if fault-simulating,
   *  save the current fault and injected value to file
   */
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    if (error > 0) begin
      // coverage off b

      `uvm_info("RED", $sformatf("Found %d errors", error), UVM_MEDIUM);

`ifdef FAULT_INJECTION_CAMPAIGN
      // Stop fault simulation on error throwing UVM_ERROR
      save_current_fault_to_file(injected_fault, injected_value, 1);
      `uvm_error("SCOREBOARD", "[SCOREBOARD] ========== FAULT SIMULATION ENDED ==========")
`endif  // FAULT_INJECTION_CAMPAIGN

      // coverage on b
    end else begin

`ifdef FAULT_INJECTION_CAMPAIGN
      save_current_fault_to_file(injected_fault, injected_value, 0);
`endif  // FAULT_INJECTION_CAMPAIGN

      `uvm_info("GREEN", "No error found", UVM_MEDIUM);

    end
  endfunction


endclass


`endif  // CLASS_DLX_SCOREBOARD_SVH
