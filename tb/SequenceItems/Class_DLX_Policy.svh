// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_POLICY_SVH
`define CLASS_DLX_POLICY_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;

/**
 * POLICY CLASSES :
  *  Base Policy Class allows to enforce a policy on a Sequence Item.
 */

// Base class for defining policies on Sequence Items
class Class_DLX_PolicyBase #(
    type ITEM = uvm_object
);

  /***  CLASS MEMBERS ***/

  // Randomized Sequence Item
  ITEM instr_seqitem;


  /***  CLASS METHODS ***/

  // Setter
  virtual function void set_item(ITEM instr_seqitem);
    this.instr_seqitem = instr_seqitem;
  endfunction
endclass


`endif  // CLASS_DLX_POLICY_SVH
