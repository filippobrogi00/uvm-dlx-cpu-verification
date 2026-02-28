// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_FINALSTORE_SEQUENCE_SVH
`define CLASS_DLX_FINALSTORE_SEQUENCE_SVH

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
 * "STORE" SEQUENCE:
 * Generates (DLX_RF_NUMREGS) STORE instructions to save every register's
 * contents Ri into the correponding DRAM memory address i.
 * Stores also the value of R0 to check that it does not contain a value other than 0.
 * sw #imm(rd), rs1  ====  mem[imm+rd] <- rs1
 * Represented in memory as [ OPCODE | RD | RS1 | IMM ]
 *   sw #0(r0), r0
 *   sw #1(r0), r1
 *   sw #2(r0), r2
 *   ...
 *   sw  #31(r0), r31
 */
class Class_DLX_FinalStore_Sequence extends uvm_sequence #(Class_DLX_BaseSeqItem);
  /* Factory */
  // coverage off bcs
  `uvm_object_utils(Class_DLX_FinalStore_Sequence)
  // coverage on bcs

  /*** CLASS MEMBERS ***/

  /*** CLASS METHODS ***/
  // Constructor
  function new(string name = "Class_DLX_FinalStore_Sequence");
    super.new(name);
  endfunction : new

  /**
   * BODY : Creates an Final STORE Sequence to save every
   * register into a memory location for later comparisons
   * by the Scoreboard against the corresponding Golden Model's.
   */
  virtual task body();
    Class_DLX_BaseSeqItem store_instr;

    // DEBUG:
    // `uvm_info("BLUE",
    //           $sformatf(
    //               "[ORI SEQ] Generating %0d ORI instructions to initialize registers r1–r%0d",
    //               DLX_RF_NUMREGS - 1, DLX_RF_NUMREGS - 1), UVM_MEDIUM)

    // Generate STORE instrucrtions for registers R0-R31
    for (int i = 0; i < DLX_RF_NUMREGS; i++) begin

      store_instr = Class_DLX_BaseSeqItem::type_id::create($sformatf("store_r%0d", i));

      // Start item on sequencer
      start_item(store_instr);

      // sw #imm(rd), rs1  ====  mem[imm+rd] <- rs1    mem[imm+rd] <- rs1
      store_instr.random_instruction.itype.opcode = ITYPE_OPCODE_SW;
      store_instr.random_instruction.itype.rd     = 0;  // base displacement always 0 (R0)
      store_instr.random_instruction.itype.rs1    = i;  // source register Ri contents
      store_instr.random_instruction.itype.imm    = i;  // current DRAM address i

      // DEBUG:
      // `uvm_info("BLUE", $sformatf(
      //           "[ORI SEQ] ori r%0d, r0, #0x%04h  →  RF[%0d] = 0x%04h", rd, rand_imm, rd, rand_imm
      //           ), UVM_HIGH)

      // Signal sequeencer to send next item
      finish_item(store_instr);
    end

  endtask : body

endclass

`endif  // CLASS_DLX_FINALSTORE_SEQUENCE_SVH
