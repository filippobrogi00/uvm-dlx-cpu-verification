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

/**
 * J-TYPE CONSTRAINT CLASSES : Apply constraints on J-TYPE Instructions.
 */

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
/* Constrains IMM field to be a forward branch */
class Constraint_JTYPE_IMM_ValidForwardBranch extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_ValidForwardBranch {
    instr_seqitem.random_instruction.jtype.imm inside {[0 : IRAM_DEPTH - 1]};
  }
endclass : Constraint_JTYPE_IMM_ValidForwardBranch

/* Constrains IMM field to be outside the Insturction Memory (IRAM)  */
class Constraint_JTYPE_IMM_InvalidBranch extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_InvalidBranch {
    !(instr_seqitem.random_instruction.jtype.imm inside {[0 : IRAM_DEPTH - 1]});
  }
endclass : Constraint_JTYPE_IMM_InvalidBranch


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


`endif  // CLASS_DLX_JTYPE_CONSTRAINT_SVH
