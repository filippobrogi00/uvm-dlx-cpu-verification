// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_JTYPE_SEQITEM_SVH
`define CLASS_DLX_JTYPE_SEQITEM_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;


// Include Base Sequence Item class
`include "Class_DLX_BaseSeqItem.svh"


/**************** J-TYPE BASE SEQUENCE ITEM ****************
 *      Generates a J-TYPE pseudo-random instruction.      *
 ***********************************************************/
class Class_DLX_BaseJTYPE_SeqItem extends Class_DLX_BaseSeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_BaseJTYPE_SeqItem)
  // coverage on bcs

  /* CLASS MEMBERS */
  Class_DLX_BaseSeqItem dlx_jtype_seqitem;

  // Constructor
  function new(string name = "Class_DLX_BaseJTYPE_SeqItem");
    super.new(name);
  endfunction  //new()

  /**
   * BODY : Randomize OPCODE to be an J-TYPE instruction
   **/
  virtual task body();
    dlx_jtype_seqitem = Class_DLX_BaseSeqItem::type_id::create("dlx_jtype_seqitem");

    assert (dlx_jtype_seqitem.randomize() with {
      opcode inside {JTYPE_OPCODE_J,  // j
      JTYPE_OPCODE_JAL,  // jal
      JTYPE_OPCODE_BEQZ,  // beqz
      JTYPE_OPCODE_BNEZ  // bnez
      };
    });  // assert randomize

  endtask  // body()

  /**
   * POST_BODY : Require all child classes to further randomize the instruction.
   **/
  // pure virtual task post_body();

endclass : Class_DLX_BaseJTYPE_SeqItem

/****************** J-TYPE RANDOM-FIELDS SEQUENCE ITEM ***********************
 *   Generates a J-TYPE pseudo-random instruction with randomized fields.    *
 *****************************************************************************/
class Class_DLX_RandomJTYPE_SeqItem extends Class_DLX_BaseJTYPE_SeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_RandomJTYPE_SeqItem)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_RandomJTYPE_SeqItem");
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
    assert (jtype_imm.randomize());

  endtask  // post_body()


endclass : Class_DLX_RandomJTYPE_SeqItem



/****************** J-TYPE LEGAL-FIELDS SEQUENCE ITEM ************************
 *   Generates a  J-TYPE pseudo-random instruction with legal fields.        *
 *****************************************************************************/
class Class_DLX_LegalJTYPE_SeqItem extends Class_DLX_BaseJTYPE_SeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_LegalJTYPE_SeqItem)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_LegalJTYPE_SeqItem");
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
    assert (jtype_imm.randomize() with {  // TODO: if doesnt work use super.
      jtype_imm inside {[0 : (2 ** JTYPE_IMM_FIELD_SIZE) - 1]};
    });  // assert randomize

  endtask  // post_body()

endclass : Class_DLX_LegalJTYPE_SeqItem


`endif  // CLASS_DLX_JTYPE_SEQITEM_SVH
