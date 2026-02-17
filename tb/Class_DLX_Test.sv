// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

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
      `uvm_fatal("[TEST]", "Could not get DUT interface handle")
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
    // uvm_top.print_topology();  // uvm_top is always the name of the top-level TB module
  endfunction : end_of_elaboration_phase


  /*
  * RUN PHASE:
    * Enable Coverage tracking
    * Start a Sequence for this particular Test
  * */
  virtual task run_phase(uvm_phase phase);

    /* SEQUENCES CREATION */
    // Create "I-Type instruction" test sequence
    Class_DLX_RTYPE_Sequence dlx_rtype_sequence = Class_DLX_RTYPE_Sequence::type_id::create(
        "dlx_rtype_sequence", this
    );
    
    // Create "I-Type instruction" test sequence
    Class_DLX_ITYPE_Sequence dlx_itype_sequence = Class_DLX_ITYPE_Sequence::type_id::create(
        "dlx_itype_sequence", this
    );

    // Create "J-Type instruction" test sequence
    Class_DLX_JTYPE_Sequence dlx_jtype_sequence = Class_DLX_JTYPE_Sequence::type_id::create(
        "dlx_jtype_sequence", this
    );

    // Create "Random" test sequence
    Class_DLX_RandomSequence dlx_randomsequence = Class_DLX_RandomSequence::type_id::create(
        "dlx_randomsequence", this
    );

    // Create "R-Type Signed Addition" test sequence
    Class_DLX_RTYPE_SignedADDSequence dlx_rtype_signedadd_sequence = Class_DLX_RTYPE_SignedADDSequence::type_id::create(
        "dlx_rtype_signedadd_sequence", this
    );

    // Create "R-Type Unsigned Addition" test sequence
    Class_DLX_RTYPE_UnsignedADDSequence dlx_rtype_unsignedadd_sequence = Class_DLX_RTYPE_UnsignedADDSequence::type_id::create(
        "dlx_rtype_unsignedadd_sequence", this
    );

    /* Start the test */
    super.run_phase(phase);

    // Do not let phase end
    phase.raise_objection(this);

    // Start Coverage tracking
    dlx_environment.dlx_coverage_tracker.coverageStart();

    // Start all sequences in parallel
    fork
      dlx_jtype_sequence.start(dlx_environment.dlx_agent.dlx_sequencer);
      dlx_itype_sequence.start(dlx_environment.dlx_agent.dlx_sequencer);
      dlx_rtype_sequence.start(dlx_environment.dlx_agent.dlx_sequencer);
      dlx_randomsequence.start(dlx_environment.dlx_agent.dlx_sequencer);
      dlx_rtype_signedadd_sequence.start(dlx_environment.dlx_agent.dlx_sequencer);
      dlx_rtype_unsignedadd_sequence.start(dlx_environment.dlx_agent.dlx_sequencer);
    join

    // Stop coverage tracking
    dlx_environment.dlx_coverage_tracker.coverageStop();

    // Phase can now end
    phase.drop_objection(this);

  endtask : run_phase
endclass


