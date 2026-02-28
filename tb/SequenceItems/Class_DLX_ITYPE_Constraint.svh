// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_ITYPE_CONSTRAINT_SVH
`define CLASS_DLX_ITYPE_CONSTRAINT_SVH

// Import bins constants
`include "uvm_macros.svh"
import pkg_const::*;

// Include Base Sequence Item class
`include "Class_DLX_BaseSeqItem.svh"

// Include Policy Classes
`include "Class_DLX_Policy.svh"

/**
 * CONSTRAINT CLASSES : Apply constraints on Sequence Items.
 */


/************* OPCODE CONSTRAINTS *************/

/* Constrains OPCODE field to be valid */
class Constraint_ITYPE_OPCODE_Valid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);

  constraint Constr_OPCODE_Valid {
    instr_seqitem.random_instruction.itype.opcode inside {
    // --- DLX Basic Version ---
    ITYPE_OPCODE_ADDI, ITYPE_OPCODE_SUBI, ITYPE_OPCODE_ANDI, ITYPE_OPCODE_ORI,
      ITYPE_OPCODE_XORI, ITYPE_OPCODE_SLLI, ITYPE_OPCODE_NOP, ITYPE_OPCODE_SRLI,
      ITYPE_OPCODE_SNEI, ITYPE_OPCODE_SLEI, ITYPE_OPCODE_SGEI, ITYPE_OPCODE_LW,
      ITYPE_OPCODE_SW,
    // --- DLX Pro Version ---
    ITYPE_OPCODE_ADDUI, ITYPE_OPCODE_SUBUI, ITYPE_OPCODE_SRAI, ITYPE_OPCODE_SEQI,
      ITYPE_OPCODE_SLTI, ITYPE_OPCODE_SGTI, ITYPE_OPCODE_SLTUI, ITYPE_OPCODE_SGTUI,
      ITYPE_OPCODE_SLEUI, ITYPE_OPCODE_SGEUI
    };
  }

endclass : Constraint_ITYPE_OPCODE_Valid

/* Constrains OPCODE field to be invalid */
class Constraint_ITYPE_OPCODE_Invalid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_OPCODE_Invalid {
    !(instr_seqitem.random_instruction.itype.opcode inside {
    // --- DLX Basic Version ---
    ITYPE_OPCODE_ADDI, ITYPE_OPCODE_SUBI, ITYPE_OPCODE_ANDI, ITYPE_OPCODE_ORI,
      ITYPE_OPCODE_XORI, ITYPE_OPCODE_SLLI, ITYPE_OPCODE_NOP, ITYPE_OPCODE_SRLI,
      ITYPE_OPCODE_SNEI, ITYPE_OPCODE_SLEI, ITYPE_OPCODE_SGEI, ITYPE_OPCODE_LW,
      ITYPE_OPCODE_SW,
    // --- DLX Pro Version ---
    ITYPE_OPCODE_ADDUI, ITYPE_OPCODE_SUBUI, ITYPE_OPCODE_SRAI, ITYPE_OPCODE_SEQI,
      ITYPE_OPCODE_SLTI, ITYPE_OPCODE_SGTI, ITYPE_OPCODE_SLTUI, ITYPE_OPCODE_SGTUI,
      ITYPE_OPCODE_SLEUI, ITYPE_OPCODE_SGEUI
    });
  }
endclass : Constraint_ITYPE_OPCODE_Invalid



/************* RS1 CONSTRAINTS *************/

/* Constrains RS1 field to be valid, among all possible registers */
class Constraint_ITYPE_RS1_FullRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RS1_FullRange {
    instr_seqitem.random_instruction.itype.rs1 inside {[0 : DLX_RF_NUMREGS - 1]};
  }
endclass : Constraint_ITYPE_RS1_FullRange

/* Constrains RS1 field to be valid, but only inside a restricted number of registers.
  Can be useful to mimick RAW, WAW and WAR hazards */
class Constraint_ITYPE_RS1_RestrictedRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RS1_RestrictedRange {
    instr_seqitem.random_instruction.itype.rs1 inside {[0 : NUMREGS_RESTRICTED]};
  }
endclass : Constraint_ITYPE_RS1_RestrictedRange


/************* RD CONSTRAINTS *************/

/* Constrains RD field to be valid, among all possible registers */
class Constraint_ITYPE_RD_FullRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RD_FullRange {
    instr_seqitem.random_instruction.itype.rd inside {[0 : DLX_RF_NUMREGS - 1]};
  }
endclass : Constraint_ITYPE_RD_FullRange

/* Constrains RD field to be valid, but only inside a restricted number of registers.
  Can be useful to mimick RAW, WAW and WAR hazards */
class Constraint_ITYPE_RD_RestrictedRange extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_RD_RestrictedRange {
    instr_seqitem.random_instruction.itype.rs1 inside {[0 : NUMREGS_RESTRICTED]};
  }
endclass : Constraint_ITYPE_RD_RestrictedRange


/************* IMM CONSTRAINTS *************/

/* Constrains IMM field to be valid */
class Constraint_ITYPE_IMM_Valid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_Valid {
    instr_seqitem.random_instruction.itype.imm
        inside {[-2 ** (ITYPE_IMM_FIELD_SIZE - 1) : (2 ** (ITYPE_IMM_FIELD_SIZE - 1)) - 1]};
  }
endclass : Constraint_ITYPE_IMM_Valid

/* Constrains IMM field to be zero */
class Constraint_ITYPE_IMM_Zero extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_Zero {instr_seqitem.random_instruction.itype.imm inside {0};}
endclass : Constraint_ITYPE_IMM_Zero

/* Constrains IMM field to be 1 */
class Constraint_ITYPE_IMM_One extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_One {instr_seqitem.random_instruction.itype.imm inside {1};}
endclass : Constraint_ITYPE_IMM_One

/* Constrains IMM field to be -1 */
class Constraint_ITYPE_IMM_MinusOne extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_MinusOne {instr_seqitem.random_instruction.itype.imm inside {-1};}
endclass : Constraint_ITYPE_IMM_MinusOne

/* Constrains IMM field to be its maximum value (either as signed or unsigned, depending on the instruction) */
class Constraint_ITYPE_IMM_MaxValue extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_MaxValue {
    if (instr_seqitem.random_instruction.itype.opcode inside {
          ITYPE_OPCODE_ADDI, ITYPE_OPCODE_SUBI, ITYPE_OPCODE_SLTI, ITYPE_OPCODE_SGTI, ITYPE_OPCODE_SLEI, ITYPE_OPCODE_SGEI
    }) {
      // Constrain as signed
      instr_seqitem.random_instruction.itype.imm inside {get_max_value_signed(
          ITYPE_IMM_FIELD_SIZE
      )};
    } else {
      // Constrain as unsigned
      instr_seqitem.random_instruction.itype.imm inside {get_max_value_unsigned(
          ITYPE_IMM_FIELD_SIZE
      )};
    }
  }
endclass : Constraint_ITYPE_IMM_MaxValue

/* Constrains IMM field to be its minimum value (either as signed or unsigned, depending on the instruction) */
class Constraint_ITYPE_IMM_MinValue extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_IMM_MinValue {
    if (instr_seqitem.random_instruction.itype.opcode inside {
          ITYPE_OPCODE_ADDI, ITYPE_OPCODE_SUBI, ITYPE_OPCODE_SLTI, ITYPE_OPCODE_SGTI, ITYPE_OPCODE_SLEI, ITYPE_OPCODE_SGEI
    }) {
      // Constrain as signed
      instr_seqitem.random_instruction.itype.imm inside {get_max_value_signed(
          JTYPE_IMM_FIELD_SIZE
      )};
    } else {
      // Constrain as unsigned
      instr_seqitem.random_instruction.itype.imm inside {get_max_value_unsigned(
          JTYPE_IMM_FIELD_SIZE
      )};
    }
  }
endclass : Constraint_ITYPE_IMM_MinValue



/************* LOAD/STORE OPERATIONS CONSTRAINTS *************/

/* Constrains RS1 and IMM fields such that their sum is still a valid DRAM address */
class Constraint_ITYPE_MEM_Valid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_MEM_Valid {
    if (instr_seqitem.random_instruction.itype.opcode == ITYPE_OPCODE_SW
        || instr_seqitem.random_instruction.itype.opcode == ITYPE_OPCODE_LW) {
      instr_seqitem.random_instruction.itype.rs1 inside {0};
      instr_seqitem.random_instruction.itype.imm inside {[0 : DRAM_DEPTH - 1]};
    }
  }
endclass : Constraint_ITYPE_MEM_Valid

/* Constrains RS1 and IMM fields such that their sum could be an invalid DRAM address */
class Constraint_ITYPE_MEM_Invalid extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);
  constraint Constr_MEM_Invalid {
    if (instr_seqitem.random_instruction.itype.opcode == ITYPE_OPCODE_SW
        || instr_seqitem.random_instruction.itype.opcode == ITYPE_OPCODE_LW) {
      !(instr_seqitem.random_instruction.itype.rs1 inside {0});
    }
  }
endclass : Constraint_ITYPE_MEM_Invalid



// /**************** I-TYPE BASE SEQUENCE ITEM ****************
//  *      Generates an I-TYPE pseudo-random instruction.     *
//  ***********************************************************/
// class Class_DLX_BaseITYPE_Constraint extends Class_DLX_PolicyBase #(Class_DLX_BaseSeqItem);

//   constraint Constr_Base_ITYPE {
//     instr_seqitem.random_instruction.itype.opcode inside {
//     // --- DLX Basic Version ---
//     ITYPE_OPCODE_ADDI,  // addi
//     ITYPE_OPCODE_SUBI,  // subi
//     ITYPE_OPCODE_ANDI,  // andi
//     ITYPE_OPCODE_ORI,  // ori
//     ITYPE_OPCODE_XORI,  // xori
//     ITYPE_OPCODE_SLLI,  // slli
//     ITYPE_OPCODE_NOP,  // nop
//     ITYPE_OPCODE_SRLI,  // srli
//     ITYPE_OPCODE_SNEI,  // snei
//     ITYPE_OPCODE_SLEI,  // slei
//     ITYPE_OPCODE_SGEI,  // sgei
//     ITYPE_OPCODE_LW,  // lw
//     ITYPE_OPCODE_SW,  // sw
//     // --- DLX Pro Version ---
//     ITYPE_OPCODE_ADDUI,  // addui
//     ITYPE_OPCODE_SUBUI,  // subui
//     ITYPE_OPCODE_SRAI,  // srai
//     ITYPE_OPCODE_SEQI,  // seqi
//     ITYPE_OPCODE_SLTI,  // slti
//     ITYPE_OPCODE_SGTI,  // sgti
//     ITYPE_OPCODE_SLTUI,  // sltui
//     ITYPE_OPCODE_SGTUI,  // sgtui
//     ITYPE_OPCODE_SLEUI,  // sleui
//     ITYPE_OPCODE_SGEUI  // sgeui
//     };
//   }

// endclass : Class_DLX_BaseITYPE_Constraint


// /****************** I-TYPE LEGAL-FIELDS SEQUENCE ITEM ************************
//  *   Generates an I-TYPE pseudo-random instruction with legal fields.        *
//  *****************************************************************************/
// class Class_DLX_LegalITYPE_Constraint extends Class_DLX_BaseITYPE_Constraint;

//   // NOTE: Constrain using only R1-R4 registers so that test program mimicks
//   // typical WAR, WAW, RAW hazards.
//   constraint Constr_Legal_ITYPE {
//     // Register fields constraints
//     instr_seqitem.random_instruction.itype.rs1 inside {[0 : NUMREGS_RESTRICTED]};
//     instr_seqitem.random_instruction.itype.rd inside {[0 : NUMREGS_RESTRICTED]};

//   }

// endclass : Class_DLX_LegalITYPE_Constraint


// /****************** I-TYPE RANDOM-FIELDS SEQUENCE ITEM ***********************
//  *   Generates an I-TYPE pseudo-random instruction with randomized fields.   *
//  *****************************************************************************/
// class Class_DLX_RandomITYPE_Constraint extends Class_DLX_BaseITYPE_Constraint;

//   constraint Constr_Random_ITYPE {
//     instr_seqitem.random_instruction.itype.rs1 inside {[0 : DLX_RF_NUMREGS - 1]};
//     instr_seqitem.random_instruction.itype.rd inside {[0 : DLX_RF_NUMREGS - 1]};
//     instr_seqitem.random_instruction.itype.imm inside { [-2**(ITYPE_IMM_FIELD_SIZE-1) : (2**(ITYPE_IMM_FIELD_SIZE-1)) -1 ] };
//   }

// endclass : Class_DLX_RandomITYPE_Constraint

`endif  // CLASS_DLX_ITYPE_CONSTRAINT_SVH

