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
  /* Factory */
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Monitor)
  // coverage on bcs

  // Virtual interfaces handles
  virtual Iface_DLX                          dlx_dut_iface;
  virtual Iface_Probe_IR                     dlx_ir_iface;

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
      `uvm_fatal("[MONITOR]", "Could not get handle to DUV interface!")
    end

    // Get IR Probe virtual interface handle from configuration DB
    if (!uvm_config_db#(virtual Iface_Probe_IR)::get(this, "", "dlx_ir_iface", dlx_ir_iface)) begin
      `uvm_fatal("[MONITOR]", "Could not get handle to IR Probe interface!")
    end

    // Get event from UVM DB
    if (!uvm_config_db#(uvm_event)::get(
            this, "", "event_monitor_start_sniff", event_monitor_start_sniff
        )) begin
      `uvm_fatal("[MONITOR]", "Could not retreive \"event_monitor_start_sniff\" event from UVM DB!")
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

    // `uvm_info("RED", "MONITOR ALIVE", UVM_MEDIUM)

    // Wait for start (program is being executed by both reference C model and DUV).
    // NOTE: ptrigger allows to continue when an event has already occurred.
    // event_monitor_start_sniff.wait_ptrigger();

    /* At every CC, check if the current instruction is a STORE, and if so,
       immediately signal the Screoboard to perform a check against the golden C model. */
    // TODO: FIXME: Might be necessary to wait the NEXT CC for each instr. to be sure
    // that the content has actually been memorized! (however, DRAM is combinational)

    /* Loop for all Sequences (programs) */
    forever begin

      // Wait for event to start monitoring current program STOREs
      `uvm_info("RED", "[MONITOR] DEBUG: ================= PROGRAM MONITORING =================",
                UVM_MEDIUM)
      event_monitor_start_sniff.wait_ptrigger();
      event_monitor_start_sniff.reset();

      // Monitor DUV interface transactions until program has not finished (DUT/C Model synchronous execution)
      for (int i = 0; i < IRAM_DEPTH; i++) begin

        /* Send the transaction item to Subscribers */

        // Create instruction packet to broadcast to other components with the instruction
        // that the DUV is currently executing
        Class_DLX_BaseSeqItem current_instr_packet = Class_DLX_BaseSeqItem::type_id::create(
            "current_instr_packet", this
        );

        // Wait for the next instruction and fill packet with Probe interface values
        #(CLKPERIOD);
        case (check_instr_type(
            current_instr_packet.random_instruction
        ))
          I_TYPE: begin
            current_instr_packet.random_instruction.itype.opcode = dlx_ir_iface.IR.itype.opcode;  // opcode
            current_instr_packet.random_instruction.itype.rd = dlx_ir_iface.IR.itype.rd;  // rd
            current_instr_packet.random_instruction.itype.rs1 = dlx_ir_iface.IR.itype.rs1;  // rs1
            current_instr_packet.random_instruction.itype.imm = dlx_ir_iface.IR.itype.imm;  // imm
          end
          R_TYPE: begin
            current_instr_packet.random_instruction.rtype.opcode = dlx_ir_iface.IR.rtype.opcode;  // opcode
            current_instr_packet.random_instruction.rtype.rd = dlx_ir_iface.IR.rtype.rd;  // rd
            current_instr_packet.random_instruction.rtype.rs1 = dlx_ir_iface.IR.rtype.rs1;  // rs1
            current_instr_packet.random_instruction.rtype.rs2 = dlx_ir_iface.IR.rtype.rs2;  // rs2
            current_instr_packet.random_instruction.rtype.func = dlx_ir_iface.IR.rtype.func; // func
          end
          J_TYPE: begin
            current_instr_packet.random_instruction.jtype.opcode = dlx_ir_iface.IR.jtype.opcode;  // opcode
            current_instr_packet.random_instruction.jtype.imm = dlx_ir_iface.IR.jtype.imm;  // imm
          end
          default: `uvm_info("RED", "[MONITOR] Unrecognized instruction!", UVM_MEDIUM)
        endcase
`ifdef FAULT_INJECTION_CAMPAIGN
				mismatchFlag = dlx_dut_iface.mismatchFlag;
`endif
        // Broadcast STORE instruction to subscribers (Scoreboard and CoverageTracker)
        `uvm_info("BLUE", "Current instruction:", UVM_MEDIUM)
        print_instr_mnemonic(current_instr_packet.random_instruction);
        analysis_port.write(current_instr_packet);
      end  // for program

    end  // forever

  endtask : run_phase

endclass

`endif  // CLASS_DLX_MONITOR_SVH
