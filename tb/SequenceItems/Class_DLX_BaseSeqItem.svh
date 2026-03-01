// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_BASESEQITEM_SVH
`define CLASS_DLX_BASESEQITEM_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;

// Include Policy class
`include "Class_DLX_Policy.svh"

/***************************** BASE SEQUENCE ITEM ***********************************
 * Base (Abstract) Sequence Item class without any constraints.                     *
 * NOTE: Each Sequence Item class generates a randomized CPU instruction, which     *
 * gets composed into a pseudo-random test program in a Sequence class by applying  *
 * constraints specified by instantiating Constraint Classes and adding them to     *
 * the Policy List of the current Sequence Item.                                    *
 ************************************************************************************/


class Class_DLX_BaseSeqItem extends uvm_sequence_item;

  /* Factory */
  // coverage off
  `uvm_object_utils(Class_DLX_BaseSeqItem)
  // coverage on

  /*** CLASS MEMBERS ***/

  // IR used to randomize instruction fields
  randc instr_t random_instruction;
`ifdef FAULT_INJECTION_CAMPAIGN
  logic mismatchFlag;
`endif

  // Policy List
  rand Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem) policy_list[$];


  /*** CLASS METHODS ***/

  // Constructor
  function new(string name = "Class_DLX_BaseSeqItem");
    super.new(name);
  endfunction

  /* Add Constraint into Policy List */
  function void add(Class_DLX_PolicyBase#(Class_DLX_BaseSeqItem) policy);
    policy_list.push_back(policy);
  endfunction

  /**
   * PRE-RANDOMIZE: Link current object to Policy List.
   */
  function void pre_randomize();
    // Class_DLX_PolicyBase#(Class_DLX_BaseSeqItem) null_policy =;
    foreach (policy_list[i]) begin
      if (policy_list[i] != null) begin
        policy_list[i].set_item(this);
      end
    end
  endfunction


endclass : Class_DLX_BaseSeqItem





/******************* FULL RANDOM SEQUENCE ITEM *********************************
 *  Generates a fully-randomized (possibly invalid) instruction Sequence Item  *
 *******************************************************************************/
// class Class_DLX_Random_SeqItem extends Class_DLX_BaseSeqItem;

//   // Register to factory (does not extend uvm_component -> use uvm_component_utils)
//   // coverage off bcs
//   `uvm_component_utils(Class_DLX_Random_SeqItem)
//   // coverage on bcs

//   /* CLASS MEMBERS */
//   Class_DLX_Random_SeqItem dlx_random_seqitem;

//   // Constructor
//   function new(string name = "Class_DLX_Random_SeqItem");
//     super.new(name);
//   endfunction  //new()

//   /**
//    * BODY : Fully randomize every Sequence Item field, including OPCODE.
//    **/
//   virtual task body();
//     dlx_random_seqitem = Class_DLX_Random_SeqItem::type_id::create("dlx_random_seqitem");
//     assert (dlx_random_seqitem.randomize());
//   endtask : body


// endclass : Class_DLX_Random_SeqItem

`endif  // CLASS_DLX_BASESEQITEM_SVH
