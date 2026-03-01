// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_TEST_SVH
`define CLASS_DLX_TEST_SVH

`include "Sequences/Class_DLX_Initialization_Sequence.svh"
`include "Sequences/Class_DLX_RandomProgram_Sequence.svh"
`include "Sequences/Class_DLX_Initialization_Sequence.svh"

/*
* TEST:
  * Wrapper for many environments (only one actually used for simplicity).
  * Starts coverage tracking before initiating a series of tests.
  * Constraint Clases are created and applied to Sequences, which are then
  * sequentially started on the Sequencer.
* */

class Class_DLX_Test extends uvm_test;

  /* Factory */
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Test)
  // coverage on bcs

  /*** CLASS MEMBERS ***/

  // Environment
  Class_DLX_Environment dlx_environment;

  // Virtual interfaces handles
  virtual Iface_DLX #(
      .PC_SIZE(PC_SIZE),
      .IR_SIZE(IR_SIZE)
  ) dlx_dut_iface;
  virtual Iface_Probe_IRAM dlx_iram_iface;

  // Event for signaling that a new Sequence can be started
  uvm_event event_program_finished_execution;

  // Global (shared) Sequences among all Random program sequences to start
  Class_DLX_Initialization_Sequence global_init_seq;
  Class_DLX_FinalStore_Sequence global_store_seq;

  // Sequence List to hold every Random Program Sequence to be started
  Class_DLX_RandomProgram_Sequence sequence_list[$];

  /* Empty Sequence constraint lists */
  Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem) EMPTY_ITYPE_CONSTR[$] = {  /* Empty I-TYPE */};
  Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem) EMPTY_RTYPE_CONSTR[$] = {  /* Empty R-TYPE */};
  Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem) EMPTY_JTYPE_CONSTR[$] = {  /* Empty J-TYPE */};

  // Number of times the Test starts the Sequences.
  // NOTE: Even if the same Sequence has the same constraints in each run, the randomized
  // value inside each Sequence Item will be different.
  int test_runs;

  // Variables used to calculate the percentage of correct DUV STORE instructions
  int processed_packets;
  int num_errors;
  real result;

  /*** CLASS METHODS ***/

  // Constructor
  function new(string name = "Class_DLX_Test", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  /*
  * Test BUILD PHASE : Instantiate and build components declared above
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // coverage off b

    // Get DUV virtual interface handle from DB
    if (!uvm_config_db#(virtual Iface_DLX #(
            .PC_SIZE(PC_SIZE),
            .IR_SIZE(IR_SIZE)
        ))::get(
            this, "", "dlx_dut_iface", dlx_dut_iface
        )) begin
      `uvm_fatal("[TEST]", "Could not get DUV interface handle")
    end

    // Get IRAM Probe virtual interface handle from DB
    if (!uvm_config_db#(virtual Iface_Probe_IRAM)::get(
            this, "", "dlx_iram_iface", dlx_iram_iface
        )) begin
      `uvm_fatal("[TEST]", "Could not get IRAM interface handle")
    end

    // Get event from UVM DB
    if (!uvm_config_db#(uvm_event)::get(
            this, "", "event_program_finished_execution", event_program_finished_execution
        )) begin
      `uvm_fatal("[TEST]", "Could not get \"event_program_finished_execution\" from UVM DB!")
    end

    // Get command line argument number of tests to perform from UVM DB
    if (!uvm_config_db#(int)::get(this, "", "TEST_RUNS", test_runs)) begin
      `uvm_fatal("Class_DLX_Test", "Could not retreive \"TEST_RUNS\" variable from UVM DB!")
    end

    // coverage on b

    // Create Environment
    dlx_environment  = Class_DLX_Environment::type_id::create("dlx_environment", this);

    /* Initialization + STORE sequences creation (same for all random programs) */
    global_init_seq  = new();
    global_store_seq = new();

  endfunction : build_phase


  /*
  * END OF ELABORATION: Print modules hierarchy for easier debug
  * */
  virtual function void end_of_elaboration_phase(uvm_phase phase);
    super.end_of_elaboration_phase(phase);
    // Print topology
    // uvm_top.print_topology();  // uvm_top is always the name of the top-level TB module
  endfunction : end_of_elaboration_phase

  /* Utility Functions and Tasks */
  // Helper function to add a sequence to the sequence list
  function void sequence_add(Class_DLX_RandomProgram_Sequence seq);
    this.sequence_list.push_back(seq);
  endfunction

  // Helper function to register a set of Sequences to the sequence list
  function void register_sequences(Class_DLX_RandomProgram_Sequence sequences[$]);
    foreach (sequences[i]) begin
      sequence_add(sequences[i]);
    end
  endfunction

  // Helper task to start all sequences inside the sequence list,
  // waiting for the previous one to have finished executing on the DUV.
  // NOTE: Start first sequence before waiting to avoid deadlock.
  task start_all_sequences();
    foreach (sequence_list[i]) begin
      `uvm_info("GREEN", "[TEST] SEQUENCE STARTED", UVM_MEDIUM)
      `uvm_info("GREEN",
                "[TEST] DRIVER WILL NOW PRINT EACH INSTRUCTION AS THEY GET INSERTED INTO IRAM:",
                UVM_MEDIUM)

      /* For each Random Program Sequence to be started: */

      // First start the Initialization Sequence
      global_init_seq.start(dlx_environment.dlx_agent.dlx_sequencer);
      // Then, start the current Random Sequence
      sequence_list[i].start(dlx_environment.dlx_agent.dlx_sequencer);
      // Finally, start the final STORE Sequence
      global_store_seq.start(dlx_environment.dlx_agent.dlx_sequencer);

      `uvm_info("GREEN", "[TEST] NOW WAITING FOR PROGRAM TO COMPLETE", UVM_MEDIUM)

      // Reset event after it gets triggered by top module
      event_program_finished_execution.wait_ptrigger();
      event_program_finished_execution.reset();
      `uvm_info("GREEN", $sformatf("[TEST] SEQUENCE %0d EXECUTION COMPLETE", i), UVM_MEDIUM)
    end
  endtask

  /*
  * RUN PHASE:
    * Runs for test_runs times
    * Creates the Random Program Sequences (using Randomization Policy CLasses Lists) which will then be started
    * For each Random Program Sequence, runs first an Initialization Sequence, then
    * the actual Random Program, and finally the STORE Sequence.
  * */
  virtual task run_phase(uvm_phase phase);

    // Start collective Coverage tracking for all Test runs
    dlx_environment.dlx_coverage_tracker.coverageStart();

    for (int i = 0; i < test_runs; i++) begin

      /*** -- (CURRENT TEST ITERATION) SEQUENCES CREATION -- ***/

      // NOTE: Constraints Lists order is I, R, then J!

      /* I-TYPE Only legal program */
      Constraint_ITYPE_OPCODE_Valid itype_valid_opcode = new();
      Constraint_ITYPE_RS1_FullRange itype_full_rs1 = new();
      Constraint_ITYPE_RD_FullRange itype_full_rd = new();
      Constraint_ITYPE_IMM_Valid itype_valid_imm = new();
      Constraint_ITYPE_MEM_Valid itype_valid_mem = new();
      Class_DLX_RandomProgram_Sequence itype_valid_seq = new(
          "itype_valid_seq",
          {
            /* I-TYPE */
            itype_valid_opcode,
            itype_full_rs1,
            itype_full_rd,
            itype_valid_imm,
            itype_valid_mem
          },
          EMPTY_RTYPE_CONSTR,
          EMPTY_JTYPE_CONSTR
      );

      /*  R-TYPE Only legal program */
      Constraint_RTYPE_OPCODEFUNC_Valid rtype_valid_opcodefunc = new();
      Constraint_RTYPE_RS1_FullRange rtype_full_rs1 = new();
      Constraint_RTYPE_RS2_FullRange rtype_full_rs2 = new();
      Constraint_RTYPE_RD_FullRange rtype_full_rd = new();
      Class_DLX_RandomProgram_Sequence rtype_valid_seq = new(
          "rtype_valid_seq",
          EMPTY_ITYPE_CONSTR,
          {
            /* R-TYPE */
            rtype_valid_opcodefunc,
            rtype_full_rs1,
            rtype_full_rs2,
            rtype_full_rd
          },
          EMPTY_JTYPE_CONSTR
      );

      /* J-TYPE Only legal program */
      Constraint_JTYPE_OPCODE_Valid jtype_valid_opcode = new();
      Constraint_JTYPE_IMM_ValidForwardBranch jtype_forward_imm = new();
      Class_DLX_RandomProgram_Sequence jtype_valid_seq = new(
          "jtype_valid_seq",
          EMPTY_ITYPE_CONSTR,
          EMPTY_RTYPE_CONSTR,
          {
            /* J-TYPE */
            jtype_valid_opcode,
            jtype_forward_imm
          }
      );

      /* I-TYPE Only invalid program */
      Constraint_ITYPE_OPCODE_Invalid itype_invalid_opcode = new();
      Constraint_ITYPE_IMM_MinusOne itype_minusone_immbranch = new();
      Class_DLX_RandomProgram_Sequence itype_invalid_seq = new(
          "itype_invalid_seq",
          {  /* I-TYPE */
            itype_invalid_opcode, itype_full_rs1, itype_full_rd, itype_minusone_immbranch
          },
          EMPTY_RTYPE_CONSTR,
          EMPTY_JTYPE_CONSTR
      );


      /* R-TYPE Only invalid program */
      Constraint_RTYPE_OPCODEFUNC_Invalid rtype_invalid_opcodefunc = new();
      Class_DLX_RandomProgram_Sequence rtype_invalid_seq = new(
          "rtype_invalid_seq",
          EMPTY_ITYPE_CONSTR,
          {  /* R-TYPE */
            rtype_invalid_opcodefunc, rtype_full_rs1, rtype_full_rs2, rtype_full_rd
          },
          EMPTY_JTYPE_CONSTR
      );


      /* J-TYPE Only invalid program */
      Constraint_JTYPE_OPCODE_Invalid jtype_invalid_opcode = new();
      Constraint_JTYPE_IMM_One jtype_one_immbranch = new();
      Class_DLX_RandomProgram_Sequence jtype_invalid_seq = new(
          "jtype_invalid_seq",
          EMPTY_ITYPE_CONSTR,
          EMPTY_RTYPE_CONSTR,
          {  /* J-TYPE */
            jtype_invalid_opcode, jtype_one_immbranch
          }
      );

      /* Mixed R/J/I-TYPE Program with only legal instructions */
      Class_DLX_RandomProgram_Sequence mixed_valid_seq = new(
          "mixed_valid_seq",
          {  /* I-TYPE (restricted RS1) */
            itype_valid_opcode, itype_restr_rs1, itype_full_rd, itype_valid_imm, itype_valid_mem
          },
          {  /* R-TYPE */
            rtype_valid_opcodefunc, rtype_full_rs1, rtype_full_rs2, rtype_full_rd
          },
          {  /* J-TYPE (forward-only branch target) */
            jtype_valid_opcode, jtype_forward_imm
          }
      );

      /* Mixed R/J/I-TYPE Program with only invalid instructions */
      Class_DLX_RandomProgram_Sequence mixed_invalid_seq = new(
          "mixed_invalid_seq",
          {  /* I-TYPE  */
            itype_invalid_opcode, itype_full_rs1, itype_full_rd, itype_minusone_immbranch
          },
          {  /* R-TYPE */
            rtype_invalid_opcodefunc, rtype_full_rs1, rtype_full_rs2
          },
          {  /* J-TYPE */
            jtype_invalid_opcode, jtype_one_immbranch
          }
      );

      /* Miscellaneous Sequences */

      // Miscellaneous I-TYPE Sequence
      Class_DLX_RandomProgram_Sequence misc_itype_seq = new(
          "misc_itype_seq",
          {  /* I-TYPE (invalid immediate) */
            itype_valid_opcode, itype_full_rs1, itype_full_rd, itype_minusone_immbranch
          },
          EMPTY_RTYPE_CONSTR,
          EMPTY_JTYPE_CONSTR
      );

      // Miscellaneous R+I Sequence
      Constraint_ITYPE_IMM_Zero itype_zero_imm = new();
      Constraint_ITYPE_RS1_RestrictedRange itype_restr_rs1 = new();
      Constraint_RTYPE_RS1_RestrictedRange rtype_restr_rs1 = new();
      Constraint_RTYPE_RD_RestrictedRange rtype_restr_rd = new();
      Class_DLX_RandomProgram_Sequence misc_irtype_seq = new(
          "misc_irtype_seq",
          {  /* I-TYPE (invalid OPCODE and restricted RS1, immediate constrained to zero) */
            itype_invalid_opcode, itype_restr_rs1, itype_full_rd, itype_zero_imm
          },
          {  /* R-TYPE (invalid immediate, RS1 and RD registers restricted to lower
         range in order to mimick data hazards) */
            rtype_invalid_opcodefunc, rtype_restr_rs1, rtype_restr_rd, rtype_restr_rd
          },
          EMPTY_JTYPE_CONSTR
      );

      // Miscellaneous I+R+J Sequence
      Constraint_ITYPE_IMM_MaxValue itype_max_imm = new();
      Class_DLX_RandomProgram_Sequence misc_irjtype_seq = new(
          "misc_irjtype_seq",
          {  /* I-TYPE (Immediate constrained to be max value, signed
           or unsigned depending on instruction) */
            itype_valid_opcode, itype_full_rs1, itype_full_rd, itype_max_imm
          },
          {  /* R-TYPE (invalid OPCODE/FUNC) */
            rtype_invalid_opcodefunc, rtype_full_rs1, rtype_restr_rd
          },
          {  /* J-TYPE (fully valid) */
            jtype_valid_opcode, jtype_forward_imm
          }
      );


      /* Start the test */
      super.run_phase(phase);

      `uvm_info("Class_DLX_Test", $sformatf("########### TEST NUMBER %d INITIATED", i), UVM_MEDIUM)

      // Do not let phase end
      phase.raise_objection(this);

      `uvm_info("GREEN", "############ RANDOMLY-GENERATED ASSEMBLY PROGRAMS: ############",
                UVM_MEDIUM)

      // Register all sequences to start
      register_sequences({
                         // Valid Sequences
                         itype_valid_seq,
                         rtype_valid_seq,
                         jtype_valid_seq
                         // Invalid Sequences
                         //  itype_invalid_seq,
                         //  rtype_invalid_seq,
                         //  jtype_invalid_seq,
                         // Mixed Sequences
                         //  mixed_valid_seq,
                         //  mixed_invalid_seq,
                         // Miscellaneous Sequences
                         //  misc_itype_seq,
                         //  misc_irtype_seq,
                         //  misc_irjtype_seq
                         });

      // Run all random programs sequentially
      start_all_sequences();

      // Phase can now end
      phase.drop_objection(this);

    end  // for

    // Stop coverage tracking after all test runs are finished
    dlx_environment.dlx_coverage_tracker.coverageStop();

    // After every Test has been run, calculate and print the
    // percentage of correct STORE operations
    if (!uvm_config_db#(int)::get(this, "", "processed_packets", processed_packets)) begin
      `uvm_fatal("Class_DLX_Test", "Could not get \"processed_packets\" from UVM DB!")
    end
    if (!uvm_config_db#(int)::get(this, "", "num_errors", num_errors)) begin
      `uvm_fatal("Class_DLX_Test", "Could not get \"num_errors\" from UVM DB!")
    end

    if (num_errors != 0) begin
      result = processed_packets / num_errors;
      `uvm_info("GREEN", $sformatf("[TEST] STORE SUCCESS PERCENTAGE: %f", result), UVM_MEDIUM)
    end else begin
      `uvm_info("GREEN", "[TEST] STORE SUCCESS PERCENTAGE: 100%", UVM_MEDIUM)
    end



  endtask : run_phase
endclass


`endif  // CLASS_DLX_TEST_SVH
