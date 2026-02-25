// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef PKG_CONSTANTS_SVH
`define PKG_CONSTANTS_SVH

package pkg_const;
  // Import UVM macros
  `include "uvm_macros.svh"
  import uvm_pkg::*;
  // NOTE: Must be imported inside package, otherwise "scope error" arises.
  import "DPI-C" function string getenv(input string name);
  /************************
  ******* CONSTANTS *******
  *************************/

  /* PROCESSOR-SPECIFIC CONSTANTS */

  /* Simulation constants */
  localparam time CLKPERIOD = 2ns;

  /* General constants */
  localparam int NBITS = 32;  // DLX CPU Bit width
  localparam int DLX_CPU_NUMREGS = 32;  // Number of regs in the CPU

  /* Register File constants */
  localparam int RF_NUMREGS = 32;  // Number of regs inside RF
  localparam int RF_REGBITS = 32;  // Number of bits of RF registers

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
  } INSTR_TYPE;

  // Instruction operates on signed or unsigned immediate
  typedef enum {
    SIGN_TYPE,
    UNSIGN_TYPE
  } INSTR_SIGN;

  /* Instruction field aliases */
  // NOTE: Immediate fields are signed because of constraint-compliance when
  // constraining them to signed values.

  // Used to define IR_SIZE-long bit packed bit arrays.
  typedef logic [IR_SIZE-1:0] register_packed_t;
  typedef logic register_unpacked_t[IR_SIZE-1:0];

  // Intruction fields types
  typedef logic [OPCODE_FIELD_SIZE-1:0] opcode_field_t;
  typedef logic [REG_FIELD_SIZE-1:0] reg_field_t;
  typedef logic signed [ITYPE_IMM_FIELD_SIZE-1:0] itype_imm_field_t;
  typedef logic signed [JTYPE_IMM_FIELD_SIZE-1:0] jtype_imm_field_t;
  typedef logic [FUNC_FIELD_SIZE-1:0] rtype_func_field_t;

  // I_TYPE
  typedef struct packed {
    opcode_field_t opcode;
    reg_field_t rs1;
    reg_field_t rd;
    itype_imm_field_t imm;
  } instr_itype_t;

  // R_TYPE
  typedef struct packed {
    opcode_field_t opcode;
    reg_field_t rs1;
    reg_field_t rs2;
    reg_field_t rd;
    rtype_func_field_t func;
  } instr_rtype_t;

  // J_TYPE
  typedef struct packed {
    opcode_field_t opcode;
    jtype_imm_field_t imm;
  } instr_jtype_t;

  // General instruction type (could be each one of the types)
  typedef union packed {
    logic [IR_SIZE-1:0] bits;  // Raw instruction bits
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

  /* RANDOM TEST PROGRAMS-RELATED VARIABLES */
  localparam int unsigned DRAM_SIZE = 32;

  /*****************************
   * MEMORY-SPECIFIC CONSTANTS *
   *****************************/
  /*** IRAM ***/
  localparam int IRAM_DEPTH = 48;  // Number of IRAM words (locations)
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
  function INSTR_TYPE check_instr_type(logic [IR_SIZE-1:0] instruction);
    // Outer Case: Based on the Instruction Opcode (R-type is 0x0)
    logic [OPCODE_FIELD_SIZE-1:0] op;
    assign op = instruction[31:26];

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
  function INSTR_SIGN check_instr_sign(logic [IR_SIZE-1:0] instruction);

    logic [OPCODE_FIELD_SIZE-1:0] op;
    assign op = instruction[31:26];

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
  function instr_t get_instr_type(logic [IR_SIZE-1:0] instruction);
    if (check_instr_type(instruction) == I_TYPE) begin
      // Assign I_TYPE fields to the bit array
      instr_itype_t itype_alias;
      itype_alias.opcode = instruction[31:26];
      itype_alias.rs1    = instruction[25:21];
      itype_alias.rd     = instruction[20:16];
      itype_alias.imm    = instruction[15:0];
      return itype_alias;
    end else if (check_instr_type(instruction) == R_TYPE) begin
      // Assign R_TYPE fields to the bit array
      instr_rtype_t rtype_alias;
      rtype_alias.opcode = instruction[31:26];
      rtype_alias.rs1    = instruction[25:21];
      rtype_alias.rs2    = instruction[20:16];
      rtype_alias.rd     = instruction[15:11];
      rtype_alias.func   = instruction[10:0];
      return rtype_alias;
    end else begin
      // Assign J_TYPE fields to the bit array
      instr_jtype_t jtype_alias;
      jtype_alias.opcode = instruction[31:26];
      jtype_alias.imm    = instruction[25:0];
      return jtype_alias;
    end
  endfunction

  /*** -- RANDOM PROGRAM GENERATION -- ***/

  // @brief:  Given an I/J-TYPE instruction, returns the corresponding mnemonic
  //          OPCODE field string to be used when writing a program.
  // @params:
  //    instruction: IR content to be processed
  // @return: Returns OPCODE mnemonic string for the instruction.
  function string get_ijtype_opcode_string(logic [IR_SIZE-1:0] instruction);

    string retval;

    // Safety check
    if (check_instr_type(instruction) != R_TYPE) begin

      case (instruction[31:26])
        // -- DLX Basic version:

        // J-TYPE
        JTYPE_OPCODE_J:    $cast(retval, string '{"j"});
        JTYPE_OPCODE_JAL:  $cast(retval, string '{"jal"});
        JTYPE_OPCODE_BEQZ: $cast(retval, string '{"beqz"});
        JTYPE_OPCODE_BNEZ: $cast(retval, string '{"bnez"});
        // I-TYPE
        ITYPE_OPCODE_ADDI: $cast(retval, string '{"addi"});
        ITYPE_OPCODE_LW:   $cast(retval, string '{"lw"});
        ITYPE_OPCODE_SW:   $cast(retval, string '{"sw"});
        ITYPE_OPCODE_SUBI: $cast(retval, string '{"subi"});
        ITYPE_OPCODE_ANDI: $cast(retval, string '{"andi"});
        ITYPE_OPCODE_ORI:  $cast(retval, string '{"ori"});
        ITYPE_OPCODE_XORI: $cast(retval, string '{"xori"});
        ITYPE_OPCODE_SLLI: $cast(retval, string '{"slli"});
        ITYPE_OPCODE_NOP:  $cast(retval, string '{"nop"});
        ITYPE_OPCODE_SRLI: $cast(retval, string '{"srli"});
        ITYPE_OPCODE_SNEI: $cast(retval, string '{"snei"});
        ITYPE_OPCODE_SLEI: $cast(retval, string '{"slei"});
        ITYPE_OPCODE_SGEI: $cast(retval, string '{"sgei"});

        // -- DLX PRO version:
        ITYPE_OPCODE_ADDUI: $cast(retval, string '{"addui"});
        ITYPE_OPCODE_SUBUI: $cast(retval, string '{"subui"});
        ITYPE_OPCODE_SRAI:  $cast(retval, string '{"srai"});
        ITYPE_OPCODE_SEQI:  $cast(retval, string '{"seqi"});
        ITYPE_OPCODE_SLTI:  $cast(retval, string '{"slti"});
        ITYPE_OPCODE_SGTI:  $cast(retval, string '{"sgti"});
        ITYPE_OPCODE_SLTUI: $cast(retval, string '{"sltui"});
        ITYPE_OPCODE_SGTUI: $cast(retval, string '{"sgtui"});
        ITYPE_OPCODE_SLEUI: $cast(retval, string '{"sleui"});
        ITYPE_OPCODE_SGEUI: $cast(retval, string '{"sgeui"});

        default: $cast(retval, string '{"XXX"});
      endcase

    end else begin
      // coverage off
      `uvm_error("RED", "get_ijtype_opcode_string(): Wrong instruction type!")
      // coverage on
      $cast(retval, string '{"ERR"});
    end

    return retval;

  endfunction : get_ijtype_opcode_string

  // @brief:  Given an R-TYPE instruction, returns the corresponding mnemonic
  //          OPCODE field string to be used when writing a program.
  // @params:
  //    instruction: IR content to be processed
  // @return: Returns OPCODE mnemonic string for the instruction.
  function string get_rtype_func_string(logic [IR_SIZE-1:0] instruction);

    string retval;

    // Safety check
    if (check_instr_type(instruction[31:26]) == R_TYPE) begin

      case (instruction[10:0])
        // -- DLX Basic version
        RTYPE_FUNC_SLL: $cast(retval, string '{"sll"});
        RTYPE_FUNC_SRL: $cast(retval, string '{"srl"});
        RTYPE_FUNC_ADD: $cast(retval, string '{"add"});
        RTYPE_FUNC_SUB: $cast(retval, string '{"sub"});
        RTYPE_FUNC_OR:  $cast(retval, string '{"or"});
        RTYPE_FUNC_XOR: $cast(retval, string '{"xor"});
        RTYPE_FUNC_SNE: $cast(retval, string '{"sne"});
        RTYPE_FUNC_SLE: $cast(retval, string '{"sle"});
        RTYPE_FUNC_SGE: $cast(retval, string '{"sge"});

        // -- DLX PRO version
        RTYPE_FUNC_SRA:  $cast(retval, string '{"sra"});
        RTYPE_FUNC_ADDU: $cast(retval, string '{"addu"});
        RTYPE_FUNC_SUBU: $cast(retval, string '{"subu"});
        RTYPE_FUNC_SEQ:  $cast(retval, string '{"seq"});
        RTYPE_FUNC_SLT:  $cast(retval, string '{"slt"});
        RTYPE_FUNC_SGT:  $cast(retval, string '{"sgt"});
        RTYPE_FUNC_SLTU: $cast(retval, string '{"sltu"});
        RTYPE_FUNC_SGTU: $cast(retval, string '{"sgtu"});
        RTYPE_FUNC_SLEU: $cast(retval, string '{"sleu"});
        RTYPE_FUNC_SGEU: $cast(retval, string '{"sgeu"});

        default: $cast(retval, string '{"XXX"});
      endcase

      return retval;

    end else begin
      // coverage off
      `uvm_error("RED", "get_ijtype_opcode_string*(): Wrong instruction type!")
      return "ERR";
      // coverage on
    end

  endfunction : get_rtype_func_string

  // NOTE: Useful for random program debugging purposes.
  // @brief:  Given an instruction (IRAM memory bits), translates it into
  //          the corresponding instruction mnemonic.
  // @params:
  //    instruction: IR content to be processed
  // @return: Returns instruction mnemonic string.
  function string translate_instr_to_mnemonic(logic [IR_SIZE-1:0] instruction);

    string            mnemonic;

    static INSTR_TYPE instr_type = check_instr_type(instruction);

    if (instr_type == R_TYPE) begin
      mnemonic = get_rtype_func_string(instruction);
    end else if (instr_type == I_TYPE || instr_type == J_TYPE) begin
      mnemonic = get_ijtype_opcode_string(instruction);
    end else begin
      `uvm_error("RED", "translate_instr_to_mnemonic(): No type match!")
      $cast(mnemonic, string '{"XXX"});
    end

    return mnemonic;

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
