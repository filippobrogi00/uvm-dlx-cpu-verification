// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_ITYPE_SEQITEM_SVH
`define CLASS_DLX_ITYPE_SEQITEM_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;


// Include Base Sequence Item class
`include "Class_DLX_BaseSeqItem.svh"

/**************** I-TYPE BASE SEQUENCE ITEM ****************
 *      Generates an I-TYPE pseudo-random instruction.     *
 ***********************************************************/
class Class_DLX_BaseITYPE_SeqItem extends Class_DLX_BaseSeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_BaseITYPE_SeqItem)
  // coverage on bcs

  /* CLASS MEMBERS */

  // Constructor
  function new(string name = "Class_DLX_BaseITYPE_SeqItem");
    // DEBUG:
    super.new(name);
    `uvm_info("GREEN", "Created I-TYPE Seq Item", UVM_MEDIUM)
  endfunction  //new()

  /**
   * BODY : Randomize OPCODE to be an I-TYPE instruction
   **/
  virtual task body();
    Class_DLX_BaseSeqItem dlx_itype_seqitem = Class_DLX_BaseSeqItem::type_id::create(
        "dlx_itype_seqitem"
    );

    assert (dlx_itype_seqitem.randomize() with {
      opcode inside {
      // --- DLX Basic Version ---
      ITYPE_OPCODE_ADDI,  // addi
      ITYPE_OPCODE_SUBI,  // subi
      ITYPE_OPCODE_ANDI,  // andi
      ITYPE_OPCODE_ORI,  // ori
      ITYPE_OPCODE_XORI,  // xori
      ITYPE_OPCODE_SLLI,  // slli
      ITYPE_OPCODE_NOP,  // nop
      ITYPE_OPCODE_SRLI,  // srli
      ITYPE_OPCODE_SNEI,  // snei
      ITYPE_OPCODE_SLEI,  // slei
      ITYPE_OPCODE_SGEI,  // sgei
      ITYPE_OPCODE_LW,  // lw
      ITYPE_OPCODE_SW,  // sw
      // --- DLX Pro Version ---
      ITYPE_OPCODE_ADDUI,  // addui
      ITYPE_OPCODE_SUBUI,  // subui
      ITYPE_OPCODE_SRAI,  // srai
      ITYPE_OPCODE_SEQI,  // seqi
      ITYPE_OPCODE_SLTI,  // slti
      ITYPE_OPCODE_SGTI,  // sgti
      ITYPE_OPCODE_SLTUI,  // sltui
      ITYPE_OPCODE_SGTUI,  // sgtui
      ITYPE_OPCODE_SLEUI,  // sleui
      ITYPE_OPCODE_SGEUI  // sgeui
      };
    });  // assert randomize

    // DEBUG:
    `uvm_info("GREEN", "Randomized I-TYPE Seq Item OPCODE in body()", UVM_MEDIUM)

  endtask  // body()

  /**
   * POST_BODY : Require all child classes to further randomize the instruction.
   **/
  // pure virtual task post_body();

endclass : Class_DLX_BaseITYPE_SeqItem


/****************** I-TYPE RANDOM-FIELDS SEQUENCE ITEM ***********************
 *   Generates an I-TYPE pseudo-random instruction with randomized fields.   *
 *****************************************************************************/
class Class_DLX_RandomITYPE_SeqItem extends Class_DLX_BaseITYPE_SeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_RandomITYPE_SeqItem)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_RandomITYPE_SeqItem");
    super.new(name);
    // DEBUG:
    `uvm_info("GREEN", "Created Random I-TYPE Seq Item", UVM_MEDIUM)
  endfunction  //new()

  /**
   * POST_BODY : Randomize all fields other than OPCODE to have random values.
   **/
  virtual task post_body();
    // Run Base class Body to randomize OPCODE field
    super.body();

    // Access Base class sequence item and further randomize its
    // fields to be all random.
    assert (itype_rs1.randomize());
    assert (itype_rs2.randomize());
    assert (itype_imm.randomize());

    // DEBUG:
    `uvm_info("GREEN", "Randomized Random I-TYPE Seq Item in post_body()", UVM_MEDIUM)

  endtask  // post_body()

endclass : Class_DLX_RandomITYPE_SeqItem


/****************** I-TYPE LEGAL-FIELDS SEQUENCE ITEM ************************
 *   Generates an I-TYPE pseudo-random instruction with legal fields.        *
 *****************************************************************************/
class Class_DLX_LegalITYPE_SeqItem extends Class_DLX_BaseITYPE_SeqItem;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_LegalITYPE_SeqItem)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_LegalITYPE_SeqItem");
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
    assert (itype_rs1.randomize() with {itype_rs1 inside {[1 : NUMREGS_RESTRICTED]};});
    assert (itype_rs2.randomize() with {itype_rs2 inside {[1 : NUMREGS_RESTRICTED]};});
    assert (itype_imm.randomize() with {
      if (opcode inside {ITYPE_OPCODE_ADDI,  // addi
      ITYPE_OPCODE_SUBI,  // subi
      ITYPE_OPCODE_SNEI,  // snei
      ITYPE_OPCODE_SLEI,  // slei
      ITYPE_OPCODE_SGEI,  // sgei
      ITYPE_OPCODE_LW,  // lw
      ITYPE_OPCODE_SW,  // sw
      ITYPE_OPCODE_SRAI,  // srai
      ITYPE_OPCODE_SEQI,  // seqi
      ITYPE_OPCODE_SLTI,  // slti
      ITYPE_OPCODE_SGTI  // sgti
      }) {
        // Constrain as signed
        itype_imm inside {[-(2 ** (ITYPE_IMM_FIELD_SIZE - 1)) : +((2 ** (ITYPE_IMM_FIELD_SIZE - 1)) - 1)]};
      } else {
        // Constrain as unsigned
        itype_imm inside {[0 : (2 ** ITYPE_IMM_FIELD_SIZE) - 1]};
      }
    });

  endtask  // post_body()

endclass : Class_DLX_LegalITYPE_SeqItem

`endif  // CLASS_DLX_ITYPE_SEQITEM_SVH

