// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_JTYPE_CONSTRAINT_SVH
`define CLASS_DLX_JTYPE_CONSTRAINT_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;

// Include Base Sequence Item class
`include "Class_DLX_BaseSeqItem.svh"

// Include Policy Classes
`include "Class_DLX_Policy.svh"



/************* OPCODE CONSTRAINTS *************/

/* Constrains OPCODE field to be valid */
class Constraint_JTYPE_OPCODE_Valid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_OPCODE_Valid {
    instr_seqitem.random_instruction.jtype.opcode inside {JTYPE_OPCODE_J,  // j
    JTYPE_OPCODE_JAL,  // jal
    JTYPE_OPCODE_BEQZ,  // beqz
    JTYPE_OPCODE_BNEZ  // bnez
    };
  }
endclass : Constraint_JTYPE_OPCODE_Valid

/* Constrains OPCODE field to be invalid */
class Constraint_JTYPE_OPCODE_Invalid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_OPCODE_Invalid {
    !(instr_seqitem.random_instruction.jtype.opcode inside {JTYPE_OPCODE_J,  // j
    JTYPE_OPCODE_JAL,  // jal
    JTYPE_OPCODE_BEQZ,  // beqz
    JTYPE_OPCODE_BNEZ  // bnez
    });
  }
endclass : Constraint_JTYPE_OPCODE_Invalid




/************* IMM CONSTRAINTS *************/

/* Constrains IMM field to be valid */
class Constraint_JTYPE_IMM_Valid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_Valid {
    instr_seqitem.random_instruction.jtype.imm
        inside {[-2 ** (JTYPE_IMM_FIELD_SIZE - 1) : (2 ** (JTYPE_IMM_FIELD_SIZE - 1)) - 1]};
  }
endclass : Constraint_JTYPE_IMM_Valid

/* Constrains IMM field to be zero */
class Constraint_JTYPE_IMM_Zero extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_Zero {instr_seqitem.random_instruction.jtype.imm inside {0};}
endclass : Constraint_JTYPE_IMM_Zero

/* Constrains IMM field to be 1 */
class Constraint_JTYPE_IMM_One extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_One {instr_seqitem.random_instruction.jtype.imm inside {1};}
endclass : Constraint_JTYPE_IMM_One

/* Constrains IMM field to be -1 */
class Constraint_JTYPE_IMM_MinusOne extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_MinusOne {instr_seqitem.random_instruction.jtype.imm inside {-1};}
endclass : Constraint_JTYPE_IMM_MinusOne

/* Constrains IMM field to be a target address inside the Instruction Memory (IRAM) */
class Constraint_JTYPE_IMM_ValidBranch extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_ValidBranch {
    instr_seqitem.random_instruction.jtype.imm inside {[0 : IRAM_DEPTH - 1]};
  }
endclass : Constraint_JTYPE_IMM_ValidBranch

/* Constrains IMM field to be outside the Insturction Memory (IRAM)  */
class Constraint_JTYPE_IMM_InvalidBranch extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_InvalidBranch {
    !(instr_seqitem.random_instruction.jtype.imm inside {[0 : IRAM_DEPTH - 1]});
  }
endclass : Constraint_JTYPE_IMM_InvalidBranch





// /**************** J-TYPE BASE SEQUENCE ITEM ****************
//  *      Generates a J-TYPE pseudo-random instruction.      *
//  ***********************************************************/
// class Class_DLX_BaseJTYPE_Constraint extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);

//   constraint Constr_Base_JTYPE {
//     instr_seqitem.random_instruction.jtype.opcode inside {JTYPE_OPCODE_J,  // j
//     JTYPE_OPCODE_JAL,  // jal
//     JTYPE_OPCODE_BEQZ,  // beqz
//     JTYPE_OPCODE_BNEZ  // bnez
//     };
//   }

// endclass : Class_DLX_BaseJTYPE_Constraint


// /****************** J-TYPE LEGAL-FIELDS SEQUENCE ITEM ************************
//  *   Generates a  J-TYPE pseudo-random instruction with legal fields.        *
//  *****************************************************************************/
// class Class_DLX_LegalJTYPE_Constraint extends Class_DLX_BaseJTYPE_Constraint;

//   // Generate jumps with legal target addresses (IRAM locations).
//   constraint Constr_Legal_JTYPE {
//     instr_seqitem.random_instruction.jtype.imm inside {[0 : (2 ** JTYPE_IMM_FIELD_SIZE) - 1]};
//   }

// endclass : Class_DLX_LegalJTYPE_Constraint

// /****************** J-TYPE RANDOM-FIELDS SEQUENCE ITEM ***********************
//  *   Generates a J-TYPE pseudo-random instruction with randomized fields.    *
//  *****************************************************************************/
// class Class_DLX_RandomJTYPE_Constraint extends Class_DLX_BaseJTYPE_Constraint;

//   // Generate jumps with only legal target addresses (IRAM locations).
//   constraint Constr_Random_JTYPE {
//     instr_seqitem.random_instruction.jtype.imm inside {[0 : IRAM_DEPTH - 1]};
//   }

// endclass : Class_DLX_RandomJTYPE_Constraint


`endif  // CLASS_DLX_JTYPE_CONSTRAINT_SVH
