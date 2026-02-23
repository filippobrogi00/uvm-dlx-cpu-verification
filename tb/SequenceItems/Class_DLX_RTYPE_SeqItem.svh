// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_RTYPE_SEQITEM_SVH
`define CLASS_DLX_RTYPE_SEQITEM_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;

// Include Base Sequence Item class
`include "Class_DLX_BaseSeqItem.svh"


/**************** R-TYPE BASE SEQUENCE ITEM ****************
 *      Generates an R-TYPE pseudo-random instruction.     *
 ***********************************************************/
class Class_DLX_BaseRTYPE_SeqItem extends Class_DLX_BaseSeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_BaseRTYPE_SeqItem)
  // coverage on bcs

  /* CLASS MEMBERS */
  Class_DLX_BaseSeqItem dlx_rtype_seqitem;

  // Constructor
  function new(string name = "Class_DLX_BaseRTYPE_SeqItem");
    super.new(name);
  endfunction  //new()

  /**
   * BODY : Randomize OPCODE to be an R-TYPE instruction,
   * both OPCODE and FUNC fields needed.
   **/
  virtual task body();
    dlx_rtype_seqitem = Class_DLX_BaseSeqItem::type_id::create("dlx_rtype_seqitem");

    assert (dlx_rtype_seqitem.randomize() with {
      opcode inside {RTYPE_OPCODE};

      rtype_func inside {
      // --- DLX Basic Version ---
      RTYPE_FUNC_SLL,  // sll
      RTYPE_FUNC_SRL,  // srl
      RTYPE_FUNC_ADD,  // add
      RTYPE_FUNC_SUB,  // sub
      RTYPE_FUNC_AND,  // and
      RTYPE_FUNC_OR,  // or
      RTYPE_FUNC_XOR,  // xor
      RTYPE_FUNC_SNE,  // sne
      RTYPE_FUNC_SLE,  // sle
      RTYPE_FUNC_SGE,  // sge
      // --- DLX Pro Version ---
      RTYPE_FUNC_SRA,  // sra
      RTYPE_FUNC_ADDU,  // addu
      RTYPE_FUNC_SUBU,  // subu
      RTYPE_FUNC_SEQ,  // seq
      RTYPE_FUNC_SLT,  // slt
      RTYPE_FUNC_SGT,  // sgt
      RTYPE_FUNC_SLTU,  // sltu
      RTYPE_FUNC_SGTU,  // sgtu
      RTYPE_FUNC_SLEU,  // sleu
      RTYPE_FUNC_SGEU  // sgeu
      };


    });  // assert randomize

  endtask  // body()

  /**
   * POST_BODY : Require all child classes to further randomize the instruction.
   **/
  // pure virtual task post_body();

endclass : Class_DLX_BaseRTYPE_SeqItem

/****************** R-TYPE RANDOM-FIELDS SEQUENCE ITEM ***********************
 *   Generates an R-TYPE pseudo-random instruction with randomized fields.   *
 *****************************************************************************/
class Class_DLX_RandomRTYPE_SeqItem extends Class_DLX_BaseRTYPE_SeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_RandomRTYPE_SeqItem)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_RandomRTYPE_SeqItem");
    super.new(name);
  endfunction  //new()

  /**
   * POST_BODY : Randomize all fields other than OPCODE to have random values.
   **/
  virtual task post_body();
    // Run Base class Body to randomize OPCODE field
    super.body();

    // Access Base class sequence item and further randomize its
    // fields to be all random.
    assert (rtype_rs1.randomize());
    assert (rtype_rs2.randomize());
    assert (rtype_rd.randomize());

  endtask  // post_body()

endclass : Class_DLX_RandomRTYPE_SeqItem



/****************** R-TYPE LEGAL-FIELDS SEQUENCE ITEM ************************
 *   Generates an R-TYPE pseudo-random instruction with legal fields.        *
 *****************************************************************************/
class Class_DLX_LegalRTYPE_SeqItem extends Class_DLX_BaseRTYPE_SeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_LegalRTYPE_SeqItem)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_LegalRTYPE_SeqItem");
    super.new(name);
  endfunction  //new()

  /**
   * POST_BODY : Randomize all fields other than OPCODE to have legal values.
   **/
  virtual task post_body();
    // Run Base class Body to randomize OPCODE field
    super.body();

    // Access Base class sequence item and further randomize its
    // fields to be all random.
    // NOTE: Constrain using only R1-R4 registers so that test program mimicks
    // typical WAR, WAW, RAW hazards.
    // TODO: if doesnt work use super.
    assert (rtype_rs1.randomize() with {rtype_rs1 inside {[1 : NUMREGS_RESTRICTED]};});
    assert (rtype_rs2.randomize() with {rtype_rs2 inside {[1 : NUMREGS_RESTRICTED]};});
    assert (rtype_rd.randomize() with {rtype_rd inside {[1 : NUMREGS_RESTRICTED]};});

  endtask  // post_body()

endclass : Class_DLX_LegalRTYPE_SeqItem

`endif  // CLASS_DLX_RTYPE_SEQITEM_SVH
