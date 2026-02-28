// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_RTYPE_CONSTRAINT_SVH
`define CLASS_DLX_RTYPE_CONSTRAINT_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;

// Include Base Sequence Item class
`include "Class_DLX_BaseSeqItem.svh"

// Include Policy Classes
`include "Class_DLX_Policy.svh"



/************* OPCODE AND FUNC CONSTRAINTS *************/

/* Constrains only OPCODE field to be valid (could result in invalid instruction) */
class Constraint_RTYPE_OPCODE_Valid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_OPCODE_Valid {
    instr_seqitem.random_instruction.rtype.opcode inside {RTYPE_OPCODE};
  }
endclass : Constraint_RTYPE_OPCODE_Valid

/* Constrains OPCODE field to be invalid */
class Constraint_RTYPE_OPCODE_Invalid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_OPCODE_Invalid {
    !(instr_seqitem.random_instruction.rtype.opcode inside {RTYPE_OPCODE});
  }
endclass : Constraint_RTYPE_OPCODE_Invalid


/* Constrains only FUNC field to be valid (could result in invalid instruction) */
class Constraint_RTYPE_FUNC_Valid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_FUNC_Valid {
    instr_seqitem.random_instruction.rtype.func inside {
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
  }
endclass : Constraint_RTYPE_FUNC_Valid

/* Constrains FUNC field to be invalid */
class Constraint_RTYPE_FUNC_Invalid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_FUNC_Invalid {
    !(instr_seqitem.random_instruction.rtype.func inside {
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
    });
  }
endclass : Constraint_RTYPE_FUNC_Invalid


/* Constrains both OPCODE and FUNC fields to be valid */
class Constraint_RTYPE_OPCODEFUNC_Valid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_OPCODEFUNC_Valid {
    instr_seqitem.random_instruction.rtype.opcode inside {RTYPE_OPCODE};

    instr_seqitem.random_instruction.rtype.func inside {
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
  }
endclass : Constraint_RTYPE_OPCODEFUNC_Valid



/* Constrains both OPCODE and FUNC fields to be invalid */
class Constraint_RTYPE_OPCODEFUNC_Invalid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_OPCODEFUNC_Invalid {
    !(instr_seqitem.random_instruction.rtype.opcode inside {RTYPE_OPCODE});

    !(instr_seqitem.random_instruction.rtype.func inside {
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
    });
  }
endclass : Constraint_RTYPE_OPCODEFUNC_Invalid


/************* RS1 CONSTRAINTS *************/

/* Constrains RS1 field to be valid, among all possible registers */
class Constraint_RTYPE_RS1_FullRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RS1_FullRange {
    instr_seqitem.random_instruction.rtype.rs1 inside {[0 : DLX_RF_NUMREGS - 1]};
  }
endclass : Constraint_RTYPE_RS1_FullRange

/* Constrains RS1 field to be valid, but only inside a restricted number of registers.
  Can be useful to mimick RAW, WAW and WAR hazards */
class Constraint_RTYPE_RS1_RestrictedRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RS1_RestrictedRange {
    instr_seqitem.random_instruction.rtype.rs1 inside {[0 : NUMREGS_RESTRICTED]};
  }
endclass : Constraint_RTYPE_RS1_RestrictedRange


/************* RS2 CONSTRAINTS *************/

/* Constrains RS2 field to be valid, among all possible registers */
class Constraint_RTYPE_RS2_FullRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RS2_FullRange {
    instr_seqitem.random_instruction.rtype.rs2 inside {[0 : DLX_RF_NUMREGS - 1]};
  }
endclass : Constraint_RTYPE_RS2_FullRange

/* Constrains RS2 field to be valid, but only inside a restricted number of registers.
  Can be useful to mimick RAW, WAW and WAR hazards */
class Constraint_RTYPE_RS2_RestrictedRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RS2_RestrictedRange {
    instr_seqitem.random_instruction.rtype.rs2 inside {[0 : NUMREGS_RESTRICTED]};
  }
endclass : Constraint_RTYPE_RS2_RestrictedRange


/************* RD CONSTRAINTS *************/

/* Constrains RD field to be valid, among all possible registers */
class Constraint_RTYPE_RD_FullRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RD_FullRange {
    instr_seqitem.random_instruction.rtype.rd inside {[0 : DLX_RF_NUMREGS - 1]};
  }
endclass : Constraint_RTYPE_RD_FullRange

/* Constrains RD field to be valid, but only inside a restricted number of registers.
  Can be useful to mimick RAW, WAW and WAR hazards */
class Constraint_RTYPE_RD_RestrictedRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RD_RestrictedRange {
    instr_seqitem.random_instruction.rtype.rs1 inside {[0 : NUMREGS_RESTRICTED]};
  }
endclass : Constraint_RTYPE_RD_RestrictedRange











// /****************** R-TYPE RANDOM-FIELDS SEQUENCE ITEM ***********************
//  *   Generates an R-TYPE pseudo-random instruction with randomized fields.   *
//  *****************************************************************************/
// class Class_DLX_RandomRTYPE_Constraint extends Class_DLX_BaseRTYPE_Constraint;

//   constraint Constr_Random_RTYPE {
//     // Register fields constraints
//     instr_seqitem.random_instruction.rtype.rs1 inside {[0 : DLX_RF_NUMREGS - 1]};
//     instr_seqitem.random_instruction.rtype.rs2 inside {[0 : DLX_RF_NUMREGS - 1]};
//     instr_seqitem.random_instruction.rtype.rd inside {[0 : DLX_RF_NUMREGS - 1]};
//   }

// endclass : Class_DLX_RandomRTYPE_Constraint



// /****************** R-TYPE LEGAL-FIELDS SEQUENCE ITEM ************************
//  *   Generates an R-TYPE pseudo-random instruction with legal fields.        *
//  *****************************************************************************/
// class Class_DLX_LegalRTYPE_Constraint extends Class_DLX_BaseRTYPE_Constraint;

//   // NOTE: Constrain using only R1-R4 registers so that test program mimicks
//   // typical WAR, WAW, RAW hazards.
//   constraint Constr_Legal_RTYPE {
//     // Register fields constraints
//     instr_seqitem.random_instruction.rtype.rs1 inside {[0 : NUMREGS_RESTRICTED]};
//     instr_seqitem.random_instruction.rtype.rs2 inside {[0 : NUMREGS_RESTRICTED]};
//     instr_seqitem.random_instruction.rtype.rd inside {[0 : NUMREGS_RESTRICTED]};
//   }

// endclass : Class_DLX_LegalRTYPE_Constraint

`endif  // CLASS_DLX_RTYPE_CONSTRAINT_SVH
