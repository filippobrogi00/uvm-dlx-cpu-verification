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
  Class_DLX_Environment      dlx_environment;

  // Virtual interfaces handles
  virtual Iface_DLX #(NBITS) dlx_dut_iface;
  virtual Iface_Probe_IRAM   dlx_iram_iface;

  /*
  * Test BUILD PHASE : Instantiate and build components declared above
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // coverage off b

    // Get virtual interfaces handles from DB
    if (!uvm_config_db#(virtual Iface_DLX #(NBITS))::get(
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

    /* SEQUENCES CREATION */
    // Create "I-Type instruction" test sequence
    Class_DLX_ValidProgram_Sequence dlx_validprogram_sequence = Class_DLX_ValidProgram_Sequence::type_id::create(
        "dlx_validprogram_sequence"
    );

    /* Start the test */
    super.run_phase(phase);

    // Do not let phase end
    phase.raise_objection(this);

    // Start Coverage tracking
    dlx_environment.dlx_coverage_tracker.coverageStart();

    // Start all sequences in parallel
    fork
      dlx_validprogram_sequence.start(dlx_environment.dlx_agent.dlx_sequencer);
    join

    // Stop coverage tracking
    dlx_environment.dlx_coverage_tracker.coverageStop();

    // Phase can now end
    phase.drop_objection(this);

  endtask : run_phase
endclass


`endif  // CLASS_DLX_TEST_SVH
