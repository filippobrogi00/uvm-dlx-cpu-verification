// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_MONITOR_SVH
`define CLASS_DLX_MONITOR_SVH

/*
* MONITOR:
  * Captures signal activity from the DUV (interface), in particular STORE operations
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

  // Virtual interfaces handles
  virtual Iface_DLX #(.NBITS(NBITS))         dlx_dut_iface;
  virtual Iface_Probe_PCIR                   dlx_pcir_iface;

  // Analysis Port for broadcasting transaction object to subscriber
  // components
  uvm_analysis_port #(Class_DLX_BaseSeqItem) analysis_port;

  // Event to wait before starting to sniff memory operations.
  uvm_event                                  event_monitor_start_sniff;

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

    // Get DUV virtual interface handle from configuration DB
    if (!uvm_config_db#(virtual Iface_DLX #(
            .PC_SIZE(PC_SIZE),
            .IR_SIZE(IR_SIZE)
        ))::get(
            this, "", "dlx_dut_iface", dlx_dut_iface
        )) begin
      `uvm_error("[MONITOR]", "Could not get handle to DUV interface!")
    end

    // Get PC/IR virtual interface handle (used to check current instruction type)
    if (!uvm_config_db#(virtual Iface_Probe_PCIR)::get(
            this, "", "dlx_pcir_iface", dlx_pcir_iface
        )) begin
      `uvm_error("[MONITOR]", "Could not get handle to PC/IR interface!")
    end

    // Get event from UVM DB
    if (!uvm_config_db#(uvm_event)::get(
            this, "", "event_monitor_start_sniff", event_monitor_start_sniff
        )) begin
      `uvm_error("[MONITOR]", "Could not retreive \"event_monitor_start_sniff\" event from UVM DB!")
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

    // Wait for start (program is being executed by both reference C model and DUV)
    event_monitor_start_sniff.wait_trigger();

    /* At every CC, check if the current instruction is a STORE, and if so,
       immediately signal the Screoboard to perform a check against the golden C model. */
    // TODO: FIXME: Might be necessary to wait the NEXT CC for each instr. to be sure
    // that the content has actually been memorized! (however, DRAM is combinational)
    forever begin
      // Wait clock rising edge
      @(posedge dlx_dut_iface.Clk);

      if (check_instr_type(
              dlx_pcir_iface.IR
          ) == I_TYPE && dlx_pcir_iface.IR[31:26] == ITYPE_OPCODE_SW) begin

        // Create instruction packet to broadcast to other components
        Class_DLX_BaseSeqItem current_instr_packet = Class_DLX_BaseSeqItem::type_id::create(
            "current_instr_packet", this
        );
        current_instr_packet.random_instruction[31:26] = dlx_pcir_iface.IR[31:26];  // opcode
        current_instr_packet.random_instruction[25:21] = dlx_pcir_iface.IR[25:21];  // rs1
        current_instr_packet.random_instruction[20:16] = dlx_pcir_iface.IR[20:16];  // rd
        current_instr_packet.random_instruction[15:0]  = dlx_pcir_iface.IR[15:0];  // imm

        // Broadcast STORE instruction to subscribers (Scoreboard and CoverageTracker)
        analysis_port.write(current_instr_packet);
      end

    end

  endtask : run_phase

endclass

`endif  // CLASS_DLX_MONITOR_SVH
