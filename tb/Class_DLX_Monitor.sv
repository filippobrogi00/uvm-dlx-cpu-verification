// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

/*
* MONITOR:
  * Captures signal activity from the DUT (interface)
  * Translates it into Transaction-Level Data Objects that can be sent to
  * other components.
  * Broadcasts TLOs to both Scoreboard and CoverageTracker components
* */


// Import bins constants
import pkg_const::*;

class Class_DLX_Monitor extends uvm_monitor;
  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Monitor)
  // coverage on bcs

  // Virtual interface handle (later connected through ::get())
  virtual Iface_DLX #(.NBITS(NBITS))          dlx_dut_iface;

  // Analysis Port for broadcasting transaction object to subscriber
  // components
  uvm_analysis_port #(Class_DLX_SequenceItem) analysis_port;

  // Constructor
  function new(string name = "Class_DLX_Monitor", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  /*
  * BUILD PHASE: Create covergroup, analysis port, and get virtual interface
  * handle from DB
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create instance of declared analysis port
    analysis_port = new("analysis_port", this);

    // coverage off b

    // Get DUT virtual interface handle from configuration DB
    if (!uvm_config_db#(virtual Iface_DLX #(NBITS))::get(
            this, "", "dlx_dut_iface", dlx_dut_iface
        )) begin
      `uvm_error("[MONITOR]", "Could not get handle to DUT interface!")
    end

    // coverage on b

  endfunction : build_phase


  /*
  * RUN PHASE:
    * Monitor the interface ( forever ) to catch transactions
    * Write the result into Analysis Port (broadcast to Scoreboard) when
    * complete
  * */
  virtual task run_phase(uvm_phase phase);
    super.run_phase(phase);

    forever begin
      // Create TLO to store transaction whole transaction after
      // DUT has calculated outputs and they're available to get from the interface
      Class_DLX_SequenceItem dlx_seqitem = Class_DLX_SequenceItem::type_id::create(
          "dlx_seqitem", this
      );

      // Wait clock rising edge
      @(posedge dlx_dut_iface.ClockingBlock_DLX);
      // Inputs
      dlx_seqitem.DLX_VERIF_MODE = dlx_dut_iface.DLX_VERIF_MODE;
      dlx_seqitem.DLX_DRAM_WE_in = dlx_dut_iface.DLX_DRAM_WE_in;
      dlx_seqitem.DLX_DRAM_RE_in = dlx_dut_iface.DLX_DRAM_RE_in;
      dlx_seqitem.DLX_DRAM_ADDR_in = dlx_dut_iface.DLX_DRAM_ADDR_in;
      dlx_seqitem.DLX_DRAM_DATAIN_in = dlx_dut_iface.DLX_DRAM_DATAIN_in;

      // Outputs
      dlx_seqitem.DLX_DRAM_Out = dlx_dut_iface.DLX_DRAM_Out;

      // Broadcast data object to subscribers (Scoreboard and CoverageTracker)
      analysis_port.write(dlx_seqitem);
    end

  endtask : run_phase

endclass
