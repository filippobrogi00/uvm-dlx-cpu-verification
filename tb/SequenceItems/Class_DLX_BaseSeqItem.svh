// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_BASESEQITEM_SVH
`define CLASS_DLX_BASESEQITEM_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;


/***************************** BASE SEQUENCE ITEM ***********************************
 * Base (Abstract) Sequence Item class without any constraints.                     *
 * Each derived class constraints the Sequence Item in a specialized way.           *
 * NOTE: Each Sequence Item class generates a randomized CPU instruction, which     *
 * gets composed into a pseudo-random test program in a Sequence class.             *
 ************************************************************************************/
class Class_DLX_BaseSeqItem extends uvm_sequence_item;
  // Register to factory (does not extend uvm_component -> use uvm_object_utils)
  // coverage off bcs
  `uvm_object_utils(Class_DLX_BaseSeqItem)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_BaseSeqItem");
    super.new(name);
  endfunction

  /* SEQUENCE ITEM MEMBERS */

  // TODO: Review
  // IR used to randomize instruction fields
  randc logic [  IR_SIZE-1:0] DLX_IR              = DLX_IR;

  // Inputs
  randc logic                 DLX_VERIF_MODE;
  randc logic                 DLX_DRAM_WE_in;
  randc logic                 DLX_DRAM_RE_in;
  randc logic [DRAM_SIZE-1:0] DLX_DRAM_ADDR_in;
  randc logic [DRAM_SIZE-1:0] DLX_DRAM_DATAIN_in;

  // Outputs
  logic       [DRAM_SIZE-1:0] DLX_DRAM_Out;

  /* SEQUENCE ITEM METHODS */
  // Every child class needs to apply a specific CRG inside
  // its body() task.
  // For instruction-type (I-TYPE, J-TYPE, R-TYPE) child classes,
  // body() only randomizes OPCODE field to be of the appropiate type.
  // After that, post_body() of the corresponding sub-child classes
  // will further randomize the instruction.
  // TODO: Rewrite
  // pure virtual task body();

  // // Converts just the input fields into strings
  // virtual function void print();
  // endfunction

  // // Copies "src" seqitem fields into "dest" seqitem
  // virtual function void copy(Class_DLX_BaseSeqItem src, Class_DLX_BaseSeqItem dest);
  // endfunction


endclass : Class_DLX_BaseSeqItem


/******************* FULL RANDOM SEQUENCE ITEM *********************************
 *  Generates a fully-randomized (possibly invalid) instruction Sequence Item  *
 *******************************************************************************/
class Class_DLX_Random_SeqItem extends Class_DLX_BaseSeqItem;

  // Register to factory (does not extend uvm_component -> use uvm_component_utils)
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Random_SeqItem)
  // coverage on bcs

  /* CLASS MEMBERS */
  Class_DLX_Random_SeqItem dlx_random_seqitem;

  // Constructor
  function new(string name = "Class_DLX_Random_SeqItem");
    super.new(name);
  endfunction  //new()

  /**
   * BODY : Fully randomize every Sequence Item field, including OPCODE.
   **/
  virtual task body();
    dlx_random_seqitem = Class_DLX_Random_SeqItem::type_id::create("dlx_random_seqitem");
    assert (dlx_random_seqitem.randomize());
  endtask : body


endclass : Class_DLX_Random_SeqItem

`endif  // CLASS_DLX_BASESEQITEM_SVH
