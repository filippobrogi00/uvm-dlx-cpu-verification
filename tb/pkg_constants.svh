// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`include "pkg_golden.svh"

`ifndef PKG_CONSTANTS_SVH
`define PKG_CONSTANTS_SVH

package pkg_const;

  // Import UVM macros
  `include "uvm_macros.svh"
  import uvm_pkg::*;

  // Include C Model DPI-C functions
  import pkg_goldenmodel::*;

  // NOTE: Must be imported inside package, otherwise "scope error" arises.
  import "DPI-C" function string getenv(input string name);

  // Debug helper macro
  `define DEBUG(msg) `uvm_info("RED", $sformatf("[%0t] DEBUG: %s", $time, msg), UVM_MEDIUM)


  /************************
  ******* CONSTANTS *******
  *************************/

  /* PROCESSOR-SPECIFIC CONSTANTS */

  /* Simulation constants */
  localparam time CLKPERIOD = 2ns;

  /* Register File constants */
  localparam int DLX_RF_NUMREGS = 32;  // Number of regs inside CPU's RF

  /* Instruction-specific constants */
  localparam int PC_SIZE = 32;  // Size of PC register
  localparam int IR_SIZE = 32;  // Size of IR register
  localparam int REG_FIELD_SIZE = 5;  // Size of operand (rs1, rs2, rd) fields in I/J_TYPE instructions
  localparam int OPCODE_FIELD_SIZE = 6;  // Size of OPCODE field
  localparam int FUNC_FIELD_SIZE = 11;  // Size of FUNC field (only for R_TYPE)
  localparam int ITYPE_IMM_FIELD_SIZE = 16;  // Size of IMMediate field in I_TYPE instructions
  localparam int JTYPE_IMM_FIELD_SIZE = 26;  // Size of FUNC field in J_TYPE instructions

  /* Microcode memory-specific constants */
  localparam int CW_SIZE = 18;  // Control Word Size
  localparam int MICROCODE_MEM_SIZE = 62;  // Number of uCode memory words

  /* CONSTRAINED RANDOM GENERATION CONSTANTS */
  // Generation probabilities
  localparam int PROB_HIGH = 10;
  localparam int PROB_MED = 5;
  localparam int PROB_LOW = 1;

  /* ALU Operations */

  // Instruction types
  typedef enum {
    I_TYPE,
    J_TYPE,
    R_TYPE
  } instr_type_t;

  // Instruction operates on signed or unsigned immediate
  typedef enum {
    SIGN_TYPE,
    UNSIGN_TYPE
  } instr_sign_t;

  /* Instruction field aliases */
  // NOTE: Immediate fields are signed because of constraint-compliance when
  // constraining them to signed values.

  // Register type (packed)
  typedef logic [IR_SIZE-1:0] reg_t;

  // Intruction fields types
  typedef logic [OPCODE_FIELD_SIZE-1:0] opcode_field_t;
  typedef logic [REG_FIELD_SIZE-1:0] reg_field_t;
  typedef logic signed [ITYPE_IMM_FIELD_SIZE-1:0] itype_imm_field_t;
  typedef logic signed [JTYPE_IMM_FIELD_SIZE-1:0] jtype_imm_field_t;
  typedef logic [FUNC_FIELD_SIZE-1:0] rtype_func_field_t;

  // NOTE: The following are bit representations of instructions of
  // how the

  // I_TYPE  [ opcode(6) | rd(5) | rs1(5) | imm(16) ]
  typedef struct packed {
    opcode_field_t opcode;
    reg_field_t rd;
    reg_field_t rs1;
    itype_imm_field_t imm;
  } instr_itype_t;

  // R_TYPE [ opcode(6) | rs2(5) | rs1(5) | rd(5) | func(11) ]
  typedef struct packed {
    opcode_field_t opcode;
    reg_field_t rs2;
    reg_field_t rs1;
    reg_field_t rd;
    rtype_func_field_t func;
  } instr_rtype_t;

  // J_TYPE [ opcode(6) | imm(26) ]
  typedef struct packed {
    opcode_field_t opcode;
    jtype_imm_field_t imm;
  } instr_jtype_t;

  // General instruction type (could be each one of the types)
  typedef union packed {
    reg_t bits;  // Raw instruction bits
    instr_itype_t itype;  // Remaining fields interpreted as I_TYPE
    instr_rtype_t rtype;  // Remaining fields interpreted as R_TYPE
    instr_jtype_t jtype;  // Remaining fields interpreted as J_TYPE
  } instr_t;

  // Supported instructions
  parameter int unsigned NUM_ALU_OPCODES = $clog2(21);
  typedef logic [NUM_ALU_OPCODES-1:0] aluOpBits_t;
  // NOTE: enumerated to match source file's encoding order
  typedef enum {
    NOP_op = 0,

    /* Arithmetical Operations */
    ADD_op  = 1,   // Signed Addition
    SUB_op  = 10,  // Signed Subtraction
    ADDU_op = 13,  // Unsigned Addition
    SUBU_op = 14,  // Unsigned Subtraction

    /* Bitwise Operations */
    AND_op = 3,  // Bitwise
    OR_op  = 4,  // Bitwise
    XOR_op = 11, // Bitwise

    /* "Set if" */
    SLT_op  = 16,  // Set if Less Than
    SLE_op  = 6,   // Set Less than or Equal to
    SGT_op  = 17,  // Set Greater Than
    SGE_op  = 5,   // Set Greater than or Equal to
    SEQ_op  = 15,  // Set if Equal
    SNE_op  = 8,   // Set Not Equal to
    SLTU_op = 18,  // Set if Less Than (Unsigned)
    SLEU_op = 20,  // Set if Less Than or Equal (Unsigned)
    SGTU_op = 19,  // Set Greater Than (Unsigned)
    SGEU_op = 21,  // Set Greater Than or Equal (Unsigned)

    /* Shift */
    SLL_op = 7,  // Unsigned Logical Shift Left
    SRL_op = 9,  // Unsigned Arithmetic Shift Right
    SRA_op = 12  // Shift Right Arithmetic
  } aluOp;

  /*************************************************
  ******* CW AND ALU OPCODE FROM INSTRUCTION *******
  **************************************************/

  /***********************
   * INSTRUCTION OPCODES *
   ***********************/

  /* R-Type instructions OPCODE */
  int unsigned RTYPE_OPCODE = 0;

  /* I-Type instructions OPCODEs */
  // --- DLX Basic Version ---
  parameter int unsigned ITYPE_OPCODE_ADDI = 8;  // addi
  parameter int unsigned ITYPE_OPCODE_SUBI = 10;  // subi
  parameter int unsigned ITYPE_OPCODE_ANDI = 12;  // andi
  parameter int unsigned ITYPE_OPCODE_ORI = 13;  // ori
  parameter int unsigned ITYPE_OPCODE_XORI = 14;  // xori

  parameter int unsigned ITYPE_OPCODE_SLLI = 20;  // slli
  parameter int unsigned ITYPE_OPCODE_NOP = 21;  // nop
  parameter int unsigned ITYPE_OPCODE_SRLI = 22;  // srli

  parameter int unsigned ITYPE_OPCODE_SNEI = 25;  // snei
  parameter int unsigned ITYPE_OPCODE_SLEI = 28;  // slei
  parameter int unsigned ITYPE_OPCODE_SGEI = 29;  // sgei

  parameter int unsigned ITYPE_OPCODE_LW = 35;  // lw
  parameter int unsigned ITYPE_OPCODE_SW = 43;  // sw

  // --- DLX Pro Version ---
  parameter int unsigned ITYPE_OPCODE_ADDUI = 9;  // addui
  parameter int unsigned ITYPE_OPCODE_SUBUI = 11;  // subui
  parameter int unsigned ITYPE_OPCODE_SRAI = 23;  // srai
  parameter int unsigned ITYPE_OPCODE_SEQI = 24;  // seqi
  parameter int unsigned ITYPE_OPCODE_SLTI = 26;  // slti
  parameter int unsigned ITYPE_OPCODE_SGTI = 27;  // sgti
  parameter int unsigned ITYPE_OPCODE_SLTUI = 58;  // sltui
  parameter int unsigned ITYPE_OPCODE_SGTUI = 59;  // sgtui
  parameter int unsigned ITYPE_OPCODE_SLEUI = 60;  // sleui
  parameter int unsigned ITYPE_OPCODE_SGEUI = 61;  // sgeui

  /* J-Type instructions OPCODEs */
  parameter int unsigned JTYPE_OPCODE_J = 2;  // j
  parameter int unsigned JTYPE_OPCODE_JAL = 3;  // jal
  parameter int unsigned JTYPE_OPCODE_BEQZ = 4;  // beqz
  parameter int unsigned JTYPE_OPCODE_BNEZ = 5;  // bnez

  /******************************
   * R-TYPE INSTRUCTION FUNCS   *
   ******************************/
  // DLX Basic version
  parameter int unsigned RTYPE_FUNC_SLL = 4;  // sll
  parameter int unsigned RTYPE_FUNC_SRL = 6;  // srl
  parameter int unsigned RTYPE_FUNC_ADD = 32;  // add
  parameter int unsigned RTYPE_FUNC_SUB = 34;  // sub
  parameter int unsigned RTYPE_FUNC_AND = 36;  // and
  parameter int unsigned RTYPE_FUNC_OR = 37;  // or
  parameter int unsigned RTYPE_FUNC_XOR = 38;  // xor
  parameter int unsigned RTYPE_FUNC_SNE = 41;  // sne
  parameter int unsigned RTYPE_FUNC_SLE = 44;  // sle
  parameter int unsigned RTYPE_FUNC_SGE = 45;  // sge

  // DLX Pro version
  parameter int unsigned RTYPE_FUNC_SRA = 7;  // sra
  parameter int unsigned RTYPE_FUNC_ADDU = 33;  // addu
  parameter int unsigned RTYPE_FUNC_SUBU = 35;  // subu
  parameter int unsigned RTYPE_FUNC_SEQ = 40;  // seq
  parameter int unsigned RTYPE_FUNC_SLT = 42;  // slt
  parameter int unsigned RTYPE_FUNC_SGT = 43;  // sgt
  parameter int unsigned RTYPE_FUNC_SLTU = 58;  // sltu
  parameter int unsigned RTYPE_FUNC_SGTU = 59;  // sgtu
  parameter int unsigned RTYPE_FUNC_SLEU = 60;  // sleu
  parameter int unsigned RTYPE_FUNC_SGEU = 61;  // sgeu

  /************************************
   * SEQUENCE ITEM-SPECIFIC CONSTANTS *
   ************************************/
  // Restricted number of used registers in CRG for
  // mimicking hazards in program execution.
  const int unsigned NUMREGS_RESTRICTED = 4;

  /*****************************
   * MEMORY-SPECIFIC CONSTANTS *
   *****************************/
  /*** IRAM ***/
  // WARN: Needs to be kept in sync with Golden Model and DUT!
  localparam int IRAM_DEPTH = 10240;  // Number of IRAM words (locations)
  localparam int IRAM_WORD_SIZE = 32;  // Bits of a IRAM word
  // (Word Size x Depth) IRAM Memory matrix type.
  // NOTE: Since this must mimick VHDL IRAM Type, rows and columns are inverted.
  typedef logic [IRAM_WORD_SIZE] iram_mem_t[IRAM_DEPTH];

  /*** DRAM ***/
  localparam int DRAM_DEPTH = 48;  // Number of DRAM words (locations)
  localparam int DRAM_WORD_SIZE = 32;  // Bits of a DRAM word
  // NOTE: Since this must mimick VHDL IRAM Type, rows and columns are inverted.
  typedef logic [DRAM_WORD_SIZE] dram_mem_t[DRAM_DEPTH];

  /************
  * FUNCTIONS *
  ************/

  /*** -- CONSTRAINED RANDOM GENERATION -- ***/

  // Get minimum signed value on nbits
  function int signed get_min_value_signed(int nbits);
    return -(2 ** (nbits - 1));
  endfunction
  // Get maximum signed value on nbits
  function int signed get_max_value_signed(int nbits);
    return (2 ** (nbits - 1)) - 1;
  endfunction
  // Get minimum unsigned value on nbits
  function int unsigned get_min_value_unsigned(int nbits);
    return 0;
  endfunction
  // Get maximum unsigned value on nbits
  function int unsigned get_max_value_unsigned(int nbits);
    return (2 ** nbits) - 1;
  endfunction


  /*** -- INSTRUCTIONS PROCESSING -- ***/

  // NOTE: Disable coverage for these functions because they are
  // only used for CRG, and not in "runtime" code.
  // coverage off

  // @brief Helper function to check type of instruction.
  // @return One of I_TYPE, R_TYPE, J_TYPE constants.
  function instr_type_t check_instr_type(instr_t instruction);
    // Outer Case: Based on the Instruction Opcode (R-type is 0x0)
    automatic opcode_field_t op = instruction.itype.opcode;

    case (op)

      /* ALU Opcode for R-Type Instructions */
      RTYPE_OPCODE: return R_TYPE;

      /* ALU Opcode for J-Type Instructions */
      JTYPE_OPCODE_J,  // j
      JTYPE_OPCODE_JAL,  // jal
      JTYPE_OPCODE_BEQZ,  // beqz
      JTYPE_OPCODE_BNEZ:  // bnez
      return J_TYPE;

      /* ALU Opcode for I-Type Instructions */
      default: return I_TYPE;
    endcase
  endfunction

  // @brief Helper function which checks if instruction
  //        operates on signed or unsigned immediates.
  // @params:
  //    instruction: IR content to be processed
  // @return One of SIGN_TYPE or UNSIGN_TYPE.
  function instr_sign_t check_instr_sign(instr_t instruction);
    automatic opcode_field_t op = instruction.itype.opcode;

    if (check_instr_type(instruction) == I_TYPE) begin
      // Only check I_TYPE instructions
      case (op)

        ITYPE_OPCODE_ADDI,  // addi
        ITYPE_OPCODE_SUBI,  // subi
        ITYPE_OPCODE_SNEI,  // snei
        ITYPE_OPCODE_SLEI,  // slei
        ITYPE_OPCODE_SGEI,  // sgei
        ITYPE_OPCODE_LW,  // lw
        ITYPE_OPCODE_SW,  // sw
        ITYPE_OPCODE_SRAI,  // srai
        ITYPE_OPCODE_SEQI,  // seqi
        ITYPE_OPCODE_SLTI,  // slti
        ITYPE_OPCODE_SGTI:  // sgti
        return SIGN_TYPE;

        default: return UNSIGN_TYPE;
      endcase
    end
  endfunction

  // @brief:  Assigns field values to an "instruction type" variable.
  // @params
  //    instruction: IR content to be processed
  // @return: Corresponding bit array which has the instruction's fields
  // defined.
  function instr_t get_instr_type(instr_t instruction);
    if (check_instr_type(instruction) == I_TYPE) begin
      // Assign I_TYPE fields to the bit array
      instr_itype_t itype_alias;
      itype_alias.opcode = instruction.itype.opcode;
      itype_alias.rs1    = instruction.itype.rs1;
      itype_alias.rd     = instruction.itype.rd;
      itype_alias.imm    = instruction.itype.imm;
      return itype_alias;
    end else if (check_instr_type(instruction) == R_TYPE) begin
      // Assign R_TYPE fields to the bit array
      instr_rtype_t rtype_alias;
      rtype_alias.opcode = instruction.rtype.opcode;
      rtype_alias.rs1    = instruction.rtype.rs1;
      rtype_alias.rs2    = instruction.rtype.rs2;
      rtype_alias.rd     = instruction.rtype.rd;
      rtype_alias.func   = instruction.rtype.func;
      return rtype_alias;
    end else begin
      // Assign J_TYPE fields to the bit array
      instr_jtype_t jtype_alias;
      jtype_alias.opcode = instruction.jtype.opcode;
      jtype_alias.imm    = instruction.jtype.imm;
      return jtype_alias;
    end
  endfunction

  /*** -- DEBUGGING FUNCTIONS -- ***/

  // @brief:  Given an I/J-TYPE instruction, returns the corresponding mnemonic
  //          OPCODE field string to be used when writing a program.
  // @params:
  //    instruction: IR content to be processed
  // @return: Returns OPCODE mnemonic string for the instruction.
  function string get_ijtype_opcode_string(instr_t instruction);

    string retval;

    // Safety check
    if (check_instr_type(instruction) != R_TYPE) begin

      case (instruction.itype.opcode)
        // -- DLX Basic version:

        // J-TYPE
        JTYPE_OPCODE_J:    retval = "j";
        JTYPE_OPCODE_JAL:  retval = "jal";
        JTYPE_OPCODE_BEQZ: retval = "beqz";
        JTYPE_OPCODE_BNEZ: retval = "bnez";

        // I-TYPE
        ITYPE_OPCODE_ADDI: retval = "addi";
        ITYPE_OPCODE_LW:   retval = "lw";
        ITYPE_OPCODE_SW:   retval = "sw";
        ITYPE_OPCODE_SUBI: retval = "subi";
        ITYPE_OPCODE_ANDI: retval = "andi";
        ITYPE_OPCODE_ORI:  retval = "ori";
        ITYPE_OPCODE_XORI: retval = "xori";
        ITYPE_OPCODE_SLLI: retval = "slli";
        ITYPE_OPCODE_NOP:  retval = "nop";
        ITYPE_OPCODE_SRLI: retval = "srli";
        ITYPE_OPCODE_SNEI: retval = "snei";
        ITYPE_OPCODE_SLEI: retval = "slei";
        ITYPE_OPCODE_SGEI: retval = "sgei";

        // -- DLX PRO version:
        ITYPE_OPCODE_ADDUI: retval = "addui";
        ITYPE_OPCODE_SUBUI: retval = "subui";
        ITYPE_OPCODE_SRAI:  retval = "srai";
        ITYPE_OPCODE_SEQI:  retval = "seqi";
        ITYPE_OPCODE_SLTI:  retval = "slti";
        ITYPE_OPCODE_SGTI:  retval = "sgti";
        ITYPE_OPCODE_SLTUI: retval = "sltui";
        ITYPE_OPCODE_SGTUI: retval = "sgtui";
        ITYPE_OPCODE_SLEUI: retval = "sleui";
        ITYPE_OPCODE_SGEUI: retval = "sgeui";

        default: retval = "UNKNOWN_IJTYPE_OPCODE";
      endcase

    end else begin
      // Return a string to say the OPCODE is neither I nor J type.
      retval = "RTYPE_HAS_INVALID_IJTYPE_OPCODE";
    end

    return retval;

  endfunction : get_ijtype_opcode_string

  // @brief:  Given an R-TYPE instruction, returns the corresponding mnemonic
  //          OPCODE field string to be used when writing a program.
  // @params:
  //    instruction: IR content to be processed
  // @return: Returns OPCODE mnemonic string for the instruction.
  function string get_rtype_func_string(instr_t instruction);

    string retval;

    // Safety check
    if (check_instr_type(instruction) == R_TYPE) begin

      case (instruction.rtype.func)
        // -- DLX Basic version
        RTYPE_FUNC_SLL: retval = "sll";
        RTYPE_FUNC_SRL: retval = "srl";
        RTYPE_FUNC_ADD: retval = "add";
        RTYPE_FUNC_SUB: retval = "sub";
        RTYPE_FUNC_AND: retval = "and";
        RTYPE_FUNC_OR:  retval = "or";
        RTYPE_FUNC_XOR: retval = "xor";
        RTYPE_FUNC_SNE: retval = "sne";
        RTYPE_FUNC_SLE: retval = "sle";
        RTYPE_FUNC_SGE: retval = "sge";

        // -- DLX PRO version
        RTYPE_FUNC_SRA:  retval = "sra";
        RTYPE_FUNC_ADDU: retval = "addu";
        RTYPE_FUNC_SUBU: retval = "subu";
        RTYPE_FUNC_SEQ:  retval = "seq";
        RTYPE_FUNC_SLT:  retval = "slt";
        RTYPE_FUNC_SGT:  retval = "sgt";
        RTYPE_FUNC_SLTU: retval = "sltu";
        RTYPE_FUNC_SGTU: retval = "sgtu";
        RTYPE_FUNC_SLEU: retval = "sleu";
        RTYPE_FUNC_SGEU: retval = "sgeu";

        default: retval = "UNKNOWN_RTYPE_OPCODE";
      endcase

    end else begin
      // Return a string to say the FUNC is not R-type.
      retval = "IJTYPE_HAS_INVALID_RTYPE_FUNC";
    end

    return retval;

  endfunction : get_rtype_func_string

  // NOTE: Useful for random program debugging purposes.
  // @brief:  Given an instruction (IRAM memory bits), translates it into
  //          the corresponding instruction mnemonic.
  // @params:
  //    instruction: IR content to be processed
  // @return: Returns instruction OPCODE mnemonic string.
  function string get_instr_mnemonic_opcode(instr_t instruction);

    string                 mnemonic;

    automatic instr_type_t instr_type = check_instr_type(instruction);

    if (instr_type == R_TYPE) begin
      mnemonic = get_rtype_func_string(instruction);
    end else if (instr_type == I_TYPE || instr_type == J_TYPE) begin
      mnemonic = get_ijtype_opcode_string(instruction);
    end else begin
      `uvm_fatal("RED", "get_instr_mnemonic_opcode(): No type match!")
      mnemonic = "INVALID_OPCODE";
    end

    return mnemonic;

  endfunction

  // NOTE: Useful for random program debugging purposes.
  // @brief:  Given an instruction, prints it into its mnemonic format.
  // @params:
  //    instr: IR content to be processed
  // @return: Returns full instruction mnemonic string.
  function string get_instr_mnemonic(instr_t instr);

    // Get OPCODE mnemonic
    automatic string opcode_mnemonic = get_instr_mnemonic_opcode(instr);
    automatic string ret_instr_mnemonic;

    // Build detailed instruction string based on type
    case (check_instr_type(
        instr
    ))

      /* I-TYPE */
      I_TYPE: begin
        // Special format for NOP (no fields)
        if (instr.itype.opcode == ITYPE_OPCODE_NOP) begin
          ret_instr_mnemonic = $sformatf("%-8s", opcode_mnemonic);
        end else if (instr.itype.opcode == ITYPE_OPCODE_LW) begin
          // Special format for LW instructions: LW rd, imm(rs1)
          ret_instr_mnemonic = $sformatf(
              "%-8s r%0d, %0d(r%0d)",
              opcode_mnemonic,
              instr.itype.rd,
              $signed(
                  instr.itype.imm
              ),
              instr.itype.rs1
          );
        end else if (instr.itype.opcode == ITYPE_OPCODE_SW) begin
          //Special format for LW instructions: SW imm(rs1), rd
          ret_instr_mnemonic = $sformatf(
              "%-8s %0d(r%0d), r%0d",
              opcode_mnemonic,
              $signed(
                  instr.itype.imm
              ),
              instr.itype.rs1,
              instr.itype.rd
          );
        end else begin
          // Generic I-TYPE: opcode rd, rs1, imm
          ret_instr_mnemonic = $sformatf(
              "%-8s r%0d, r%0d, %0d",
              opcode_mnemonic,
              instr.itype.rd,
              instr.itype.rs1,
              $signed(
                  instr.itype.imm
              )
          );
        end
      end

      R_TYPE: begin
        // opcode|func rd, rs1, rs2
        ret_instr_mnemonic = $sformatf(
            "%-8s r%0d, r%0d, r%0d  [func=0x%02h]",
            opcode_mnemonic,
            instr.rtype.rd,
            instr.rtype.rs1,
            instr.rtype.rs2,
            instr.rtype.func
        );
      end

      J_TYPE: begin
        // opcode imm
        ret_instr_mnemonic = $sformatf("%-8s 0x%0h", opcode_mnemonic, instr.jtype.imm);
      end

      default: begin
        ret_instr_mnemonic = $sformatf("UNKNOWN [0x%08h]", instr.bits);
      end

    endcase

    return ret_instr_mnemonic;

  endfunction

  // Prints the instruction mnemonic
  function void print_instr_mnemonic(instr_t instruction);
    `uvm_info("BLUE", $sformatf("\t%-24s", get_instr_mnemonic(instruction)), UVM_MEDIUM);
  endfunction

  /*** DRAM-SPECIFIC FUNCTIONS ***/
  // Prints the instruction mnemonic, together with the memory address and hexadecimal content
  function void print_dram_location_data(dram_mem_t dram, int addr);
    `uvm_info("BLUE", $sformatf("0x%04h\t%08h", addr * 4, dram[addr]), UVM_MEDIUM);
  endfunction

  // Prints the entire DUV DRAM memory.
  function void print_dram(dram_mem_t dram);
    `uvm_info("GREEN", "======================== DUV DRAM CONTENTS: ========================",
              UVM_MEDIUM)
    `uvm_info("BLUE", "Address\tContent\t", UVM_MEDIUM);
    foreach (dram[i]) begin
      print_dram_location_data(dram, i);
    end
  endfunction



  /*** IRAM-SPECIFIC FUNCTIONS ***/
  // Prints the instruction mnemonic, together with the memory address and hexadecimal content
  // NOTE: Reads via uvm_hdl_read because uvm_hdl_deposit bypasses interface bindings.
  function void print_iram_location_data(iram_mem_t iram, int addr);
    logic   [IRAM_WORD_SIZE-1:0] data;
    instr_t                      instr;

    if (!uvm_hdl_read(
            $sformatf("/Module_topTestbench/dlx_toplevel/DLX_inst/IRAM_I/IRAM_mem(%0d)", addr), data
        )) begin
      `uvm_info("RED", $sformatf("[IRAM] Failed to read IRAM_mem(%0d)", addr), UVM_MEDIUM)
      return;
    end

    instr = data;
    `uvm_info("BLUE", $sformatf("0x%04h\t%08h\t%-24s", addr * 4, data, get_instr_mnemonic(instr)),
              UVM_MEDIUM);
  endfunction

  // Prints the entire DUV IRAM memory.
  function void print_iram(iram_mem_t iram);
    `uvm_info("GREEN", "======================== DUV IRAM CONTENTS: ========================",
              UVM_MEDIUM)
    `uvm_info("BLUE", "Address\tContent\t\tInstruction ([rs1] [rs2] [rd] [imm/func])", UVM_MEDIUM);
    foreach (iram[i]) begin
      print_iram_location_data(iram, i);
    end
  endfunction



  /*** GOLDEN MODEL-SPECIFIC FUNCTIONS ***/
  // cpu_get_mem_data(handle, addr) -> DRAM
  // cpu_get_iram_location_data(handle, addr) -> IRAM


  /* Golden Model IRAM */
  // Prints the instruction mnemonic, together with the memory address and hexadecimal content
  function void print_model_iram_location_data(chandle handle, int addr);
    automatic int unsigned instr = cpu_get_iram_location_data(handle, addr);
    `uvm_info("BLUE", $sformatf("0x%04h\t%08h\t%-24s", addr * 4, instr, get_instr_mnemonic(instr)),
              UVM_MEDIUM);
  endfunction

  // Prints the entire Golden Model IRAM memory.
  function void print_model_iram(chandle handle);
    automatic int i = 0;
    `uvm_info("GREEN",
              "======================== GOLDEN MODEL IRAM CONTENTS: ========================",
              UVM_MEDIUM)
    repeat (MODEL_IRAM_DEPTH) begin
      print_model_iram_location_data(handle, i);
      i++;
    end
  endfunction

  /* Golden Model DRAM */
  // Prints the location contents
  function void print_model_dram_location_data(chandle handle, int addr);
    automatic int unsigned data = cpu_get_mem_data(handle, addr);
    `uvm_info("BLUE", $sformatf("0x%04h\t%08h", addr * 4, data), UVM_MEDIUM);
  endfunction

  // Prints the entire Golden Model DRAM memory.
  function void print_model_dram(chandle handle);
    automatic int i = 0;
    `uvm_info("GREEN",
              "======================== GOLDEN MODEL DRAM CONTENTS: ========================",
              UVM_MEDIUM)
    repeat (MODEL_DRAM_DEPTH) begin
      print_model_dram_location_data(handle, i);
      i++;
    end
  endfunction


  /*** -- FAULT INJECTION CAMPAIGN -- ***/

  // @brief Save current detected faults count into file
  // @params:
  //    fault    : injected fault name (hierarchy)
  //    value    : injected Stuck-at value (0/1)
  //    detected : 1 if detected, 0 otherwise
  // NOTE: Can't use uvm_config_db::get/set
  function void save_current_fault_to_file(string fault, int value, int detected);
    // Save into file (name passed via Bash environment variable)
    int              det_fd;
    automatic string detected_faults_file = getenv("CLASSIFIED_FAULTS_FILE");
    automatic string detected_string = (detected == 1) ? "DETECTED" : "UNDETECTED";
    det_fd = $fopen(detected_faults_file, "a");
    if (!(det_fd)) begin
      `uvm_fatal("FAULT_CAMPAIGN", $sformatf("Could not open output file %s", detected_faults_file
                 ));
      $finish;
    end
    $fwrite(det_fd, $sformatf("%s\tSA-%0d\t%s\n", fault, value, detected_string));
    $fclose(det_fd);
  endfunction

  // coverage on

endpackage

`endif  // PKG_CONSTANTS_SVH
