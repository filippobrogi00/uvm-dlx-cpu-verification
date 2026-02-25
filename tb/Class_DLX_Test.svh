// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_TEST_SVH
`define CLASS_DLX_TEST_SVH

/*
* TEST:
  * Wrapper for many environments (useful for different protocols)
  * Starts coverage tracking before initiating a test on a transaction
* */

class Class_DLX_Test extends uvm_test;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Test)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_Test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Environment
  Class_DLX_Environment                                     dlx_environment;

  // Virtual interfaces handles
  virtual Iface_DLX #(.PC_SIZE(PC_SIZE), .IR_SIZE(IR_SIZE)) dlx_dut_iface;
  virtual Iface_Probe_IRAM                                  dlx_iram_iface;

  /*
  * Test BUILD PHASE : Instantiate and build components declared above
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // coverage off b

    // Get virtual interfaces handles from DB
    if (!uvm_config_db#(virtual Iface_DLX #(
            .PC_SIZE(PC_SIZE),
            .IR_SIZE(IR_SIZE)
        ))::get(
            this, "", "dlx_dut_iface", dlx_dut_iface
        )) begin
      `uvm_fatal("[TEST]", "Could not get DUV interface handle")
    end

    if (!uvm_config_db#(virtual Iface_Probe_IRAM)::get(
            this, "", "dlx_iram_iface", dlx_iram_iface
        )) begin
      `uvm_fatal("[TEST]", "Could not get IRAM interface handle")
    end

    // coverage on b

    // Create Environment
    dlx_environment = Class_DLX_Environment::type_id::create("dlx_environment", this);
  endfunction : build_phase


  /*
  * END OF ELABORATION: Print modules hierarchy for easier debug
  * */
  virtual function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    // Print topology
    uvm_top.print_topology();  // uvm_top is always the name of the top-level TB module
  endfunction : end_of_elaboration_phase


  /*
  * RUN PHASE:
    * Enable Coverage tracking
    * Start a Sequence for this particular Test
  * */
  virtual task run_phase(uvm_phase phase);

    // TODO: Add Test iteration number and outer loop here!

    /*** -- SEQUENCES CREATION (order: I, R, J type constraint lists) -- ***/

    /*  R-TYPE Only legal program */
    Constraint_RTYPE_OPCODEFUNC_Valid rtype_c1 = new();
    Constraint_RTYPE_RS1_Valid rtype_c2 = new();
    Constraint_RTYPE_RS2_Valid rtype_c3 = new();
    Constraint_RTYPE_RD_Valid rtype_c4 = new();
    Class_DLX_Sequence rtype_legal_seq = new(
        "rtype_legal_seq",
        {  /* Empty I-TYPE */},
        {
          /* R-TYPE */
          rtype_c1,
          rtype_c2,
          rtype_c3,
          rtype_c4
        },
        {  /* Empty J-TYPE */}
    );

    /* I-TYPE Only legal program */
    Constraint_ITYPE_OPCODE_Valid itype_c1 = new();
    Constraint_ITYPE_RS1_Valid itype_c2 = new();
    Constraint_ITYPE_RD_Valid itype_c3 = new();
    Constraint_ITYPE_IMM_Valid itype_c4 = new();
    Class_DLX_Sequence itype_legal_seq = new(
        "itype_legal_seq",
        {
          /* I-TYPE */
          itype_c1,
          itype_c2,
          itype_c3,
          itype_c4
        },
        {  /* Empty R-TYPE */},
        {  /* Empty J-TYPE */}
    );

    /* J-TYPE Only legal program */
    Constraint_JTYPE_OPCODE_Valid jtype_c1 = new();
    Constraint_JTYPE_IMM_Valid jtype_c2 = new();
    Class_DLX_Sequence jtype_legal_seq = new(
        "jtype_legal_seq",
        {  /* Empty I-TYPE */},
        {  /* Empty R-TYPE */},
        {
          /* J-TYPE */
          jtype_c1,
          jtype_c2
        }
    );


    /* Mixed R/J/I-TYPE Program with only legal instructions */
    // Class_DLX_Sequence jtype_legal_seq = new(
    //     "jtype_legal_seq", null, {jtype_c1, jtype_c2, jtype_c3, jtype_c4}
    // );

    // Program with only illegal instructions
    //
    // Mixed legal-illegal instructions program
    //


    /* Start the test */
    super.run_phase(phase);

    // Do not let phase end
    phase.raise_objection(this);

    // Start Coverage tracking
    dlx_environment.dlx_coverage_tracker.coverageStart();

    // Start all sequences in parallel
    fork
      itype_legal_seq.start(dlx_environment.dlx_agent.dlx_sequencer);
      rtype_legal_seq.start(dlx_environment.dlx_agent.dlx_sequencer);
      jtype_legal_seq.start(dlx_environment.dlx_agent.dlx_sequencer);
    join

    // Stop coverage tracking
    dlx_environment.dlx_coverage_tracker.coverageStop();

    // Phase can now end
    phase.drop_objection(this);

  endtask : run_phase
endclass


`endif  // CLASS_DLX_TEST_SVH
