// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_INITIALIZATION_SEQUENCE_SVH
`define CLASS_DLX_INITIALIZATION_SEQUENCE_SVH

// Import bins constants
import pkg_const::*;

// Import Base Sequence Item class
`include "../SequenceItems/Class_DLX_BaseSeqItem.svh"
// Import Policy Class
`include "../SequenceItems/Class_DLX_Policy.svh"
// Import Constraint Classes
`include "../SequenceItems/Class_DLX_ITYPE_Constraint.svh"
`include "../SequenceItems/Class_DLX_RTYPE_Constraint.svh"
`include "../SequenceItems/Class_DLX_JTYPE_Constraint.svh"


/**
 * "ORI" INITIALIZATION SEQUENCE:
 * Generates DLX_RF_NUMREGS ORI instructions to load a random value in every register.
 * Tries to write to R0 also to test that the value remains zero.
 * [ ori rd, rs1, #imm ] == rd <- rs1 | #imm
 *   ori r0, r0, #rand_imm_0
 *   ori r1, r0, #rand_imm_1
 *   ori r2, r0, #rand_imm_2
 *   ...
 *   ori r31 r0,, #rand_imm_31
 */
class Class_DLX_Initialization_Sequence extends uvm_sequence #(Class_DLX_BaseSeqItem);
  /* Factory */
  // coverage off bcs
  `uvm_object_utils(Class_DLX_Initialization_Sequence)
  // coverage on bcs

  /*** CLASS MEMBERS ***/
  // Pseudo-random ORI instruction
  Class_DLX_BaseSeqItem  ori_instr;
  // Randomized immediate field
  rand itype_imm_field_t rand_imm;
  constraint not_zero_imm {!(rand_imm inside {0});}


  /*** CLASS METHODS ***/
  // Constructor
  function new(string name = "Class_DLX_Initialization_Sequence");
    super.new(name);
  endfunction : new

  /**
   * BODY : Creates an Initialization Sequence to load random values into
   * every CPU register before executing a random program.
   */
  virtual task body();

    // DEBUG:
    // `uvm_info("BLUE",
    //           $sformatf(
    //               "[ORI SEQ] Generating %0d ORI instructions to initialize registers r1–r%0d",
    //               DLX_RF_NUMREGS - 1, DLX_RF_NUMREGS - 1), UVM_MEDIUM)

    // Generate ORI instrucrtions for registers R1-R31
    for (int i = 0; i < DLX_RF_NUMREGS; i++) begin

      ori_instr = Class_DLX_BaseSeqItem::type_id::create($sformatf("ori_r%0d", i));

      // Start item on sequencer
      start_item(ori_instr);

      // Randomize only the immediate field (without zero which is the reset value)
      if (!std::randomize(rand_imm)) begin
        `uvm_fatal("Class_DLX_Initialization_Sequence", "Failed to randomize ORI immediate field!")
      end

      // ori r0, rd, imm
      ori_instr.random_instruction.itype.opcode = ITYPE_OPCODE_ORI;
      ori_instr.random_instruction.itype.rd     = i;  // destination register Ri
      ori_instr.random_instruction.itype.rs1    = 0;  // source register always R0
      ori_instr.random_instruction.itype.imm    = rand_imm;  // random immediate value

      // DEBUG:
      // `uvm_info("BLUE", $sformatf(
      //           "[ORI SEQ] ori r%0d, r0, #0x%04h  →  RF[%0d] = 0x%04h", rd, rand_imm, rd, rand_imm
      //           ), UVM_HIGH)

      // Signal sequeencer to send next item
      finish_item(ori_instr);
    end

  endtask : body

endclass

`endif  // CLASS_DLX_INITIALIZATION_SEQUENCE_SVH
