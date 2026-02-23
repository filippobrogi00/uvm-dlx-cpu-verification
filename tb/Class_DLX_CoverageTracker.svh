// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_COVERAGETRACKER_SVH
`define CLASS_DLX_COVERAGETRACKER_SVH

/*
* COVERAGE TRACKER:
  * Implements Covegroups to track Functional Coverage
  * Current Sequence Item is broadcasted by Monitor and received by
  * Coverage Tracker, which then samples coverage.
*/
class Class_DLX_CoverageTracker extends uvm_subscriber #(Class_DLX_BaseSeqItem);
  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_CoverageTracker)
  // coverage on bcs

  // Analysis Port implementation (broadcast from Monitor)
  uvm_analysis_imp #(Class_DLX_BaseSeqItem, Class_DLX_CoverageTracker) analysis_port_imp;

  // Handle to virtual DUV interface
  virtual Iface_DLX #(NBITS) dlx_dut_iface;

  /*
  * COVERGROUPS for Functional Coverage
  * */

  // NOTE: "with function sample" => Covergroup parameterized with transaction item
  covergroup Covergroup_DLX with function sample (Class_DLX_BaseSeqItem dlx_seqitem);

    // Multi-bit
    Coverpoint_DLX_PC_to_DP: coverpoint dlx_seqitem.DLX_PC_to_DP;
    Coverpoint_DLX_IR_to_DP: coverpoint dlx_seqitem.DLX_IR_to_DP;

    // Single bit
    Coverpoint_IR_LATCH_EN: coverpoint dlx_seqitem.IR_LATCH_EN;
    Coverpoint_NPC_LATCH_EN: coverpoint dlx_seqitem.NPC_LATCH_EN;
    Coverpoint_RegA_LATCH_EN: coverpoint dlx_seqitem.RegA_LATCH_EN;
    Coverpoint_SIGN_UNSIGN_EN: coverpoint dlx_seqitem.SIGN_UNSIGN_EN;
    Coverpoint_RegIMM_LATCH_EN: coverpoint dlx_seqitem.RegIMM_LATCH_EN;
    Coverpoint_JAL_EN: coverpoint dlx_seqitem.JAL_EN;
    Coverpoint_RF_WE: coverpoint dlx_seqitem.RF_WE;

    // Multi-bit
    Coverpoint_S4_REG_ADD_WR_OUT: coverpoint dlx_seqitem.S4_REG_ADD_WR_OUT;
    Coverpoint_S5_MUX_DATAIN_OUT: coverpoint dlx_seqitem.S5_MUX_DATAIN_OUT;

  endgroup : Covergroup_DLX

  // Constructor
  function new(string name = "Class_DLX_CoverageTracker", uvm_component parent = null);
    super.new(name, parent);
    // Instantiate the covergroup
    Covergroup_DLX = new();
  endfunction

  /*
  * FUNCTIONAL COVERAGE UTILITY FUNCTIONS
  * */
  // Start coverage tracking
  virtual function void coverageStart();
    Covergroup_DLX.start();
  endfunction

  // Stop coverage tracking
  virtual function void coverageStop();
    Covergroup_DLX.stop();
  endfunction

  // Sample coverage at current time
  virtual function void coverageSample(Class_DLX_BaseSeqItem dlx_seqitem);
    Covergroup_DLX.sample(dlx_seqitem);
  endfunction

  // Return coverage
  virtual function real coverageGet();
    return Covergroup_DLX.get_inst_coverage();
  endfunction


  /*
  * BUILD PHASE: Create instance of Analysis Port
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // coverage off b

    // Get interface from config DB
    if (!uvm_config_db#(virtual Iface_DLX #(NBITS))::get(
            this, "", "dlx_dut_iface", dlx_dut_iface
        )) begin
      `uvm_error("[COVERAGE TRACKER]", "Failed to get DUV interface")
    end

    // coverage on b

    // Create analysis port
    analysis_port_imp = new("analysis_port_imp", this);
  endfunction : build_phase

  /*
  * WRITE: When Monitor sends a Sequence Item to the Scoreboard and Coverage
  * component, we sample coverage!
  * */
  // NOTE: Superclass uvm_subscriber's write() method has argument name 't',
  //  so it enforces subclasses argument names!
  // NOTE: Wrong to call super.write() as uvm_subscriber class defines write()
  //  method as PURE virtual, meaning only child classes have to give it an
  //  implementation!
  virtual function void write(Class_DLX_BaseSeqItem t);
    // super.write(t);

    // Sample coverage passing in the current Sequence Item broadcasted from
    // Monitor
    coverageSample(t);

  endfunction

  /*
  * REPORT PHASE: Report coverage at end of simulation (phase)
  * */
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    // coverage off bcs
    `uvm_info("BLUE", $sformatf(
              "********** [COVERAGE TRACKER] **********\nFunctional Coverage: %.2f%%", coverageGet()
              ), UVM_MEDIUM);
    // coverage off bcs
  endfunction : report_phase

endclass

`endif  // CLASS_DLX_COVERAGETRACKER_SVH
