// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_COVERAGETRACKER_SVH
`define CLASS_DLX_COVERAGETRACKER_SVH

/*
* COVERAGE TRACKER:
  * Implements Covegroups to track Functional Coverage
  * Current Sequence Item is broadcasted by Monitor and received by
  * Coverage Tracker, which then samples coverage.
*/
class Class_DLX_CoverageTracker extends uvm_subscriber #(Class_DLX_BaseSeqItem);
  /* Factory */
  // coverage off bcs
  `uvm_component_utils(Class_DLX_CoverageTracker)
  // coverage on bcs

  // Analysis Port implementation (broadcast from Monitor)
  uvm_analysis_imp #(Class_DLX_BaseSeqItem, Class_DLX_CoverageTracker) analysis_port_imp;

  // Handle to virtual DUV interface
  virtual Iface_DLX #(
      .PC_SIZE(PC_SIZE),
      .IR_SIZE(IR_SIZE)
  ) dlx_dut_iface;

  /*
  * COVERGROUPS for Functional Coverage
  * */

  // NOTE: "with function sample" => Covergroup parameterized with transaction item
  covergroup Covergroup_DLX with function sample (Class_DLX_BaseSeqItem current_instruction);

    // TODO: DEFINE COVERPOINTS!
    itype_op: coverpoint current_instruction.random_instruction.itype.opcode iff (check_instr_type(
        current_instruction.random_instruction
    ) == I_TYPE) {
      bins ADDI = {ITYPE_OPCODE_ADDI};
      bins ADDUI = {ITYPE_OPCODE_ADDUI};
      bins SUBI = {ITYPE_OPCODE_SUBI};
      bins SUBUI = {ITYPE_OPCODE_SUBUI};
      bins ANDI = {ITYPE_OPCODE_ANDI};
      bins ORI = {ITYPE_OPCODE_ORI};
      bins XORI = {ITYPE_OPCODE_XORI};
      bins SLLI = {ITYPE_OPCODE_SLLI};
      bins NOP = {ITYPE_OPCODE_NOP};
      bins SRLI = {ITYPE_OPCODE_SRLI};
      bins SRAI = {ITYPE_OPCODE_SRAI};
      bins SEQI = {ITYPE_OPCODE_SEQI};
      bins SNEI = {ITYPE_OPCODE_SNEI};
      bins SLTI = {ITYPE_OPCODE_SLTI};
      bins SGTI = {ITYPE_OPCODE_SGTI};
      bins SLEI = {ITYPE_OPCODE_SLEI};
      bins SGEI = {ITYPE_OPCODE_SGEI};
      bins LW = {ITYPE_OPCODE_LW};
      bins SW = {ITYPE_OPCODE_SW};
      bins SLTUI = {ITYPE_OPCODE_SLTUI};
      bins SGTUI = {ITYPE_OPCODE_SGTUI};
      bins SLEUI = {ITYPE_OPCODE_SLEUI};
      bins SGEUI = {ITYPE_OPCODE_SGEUI};
      bins illegal = default;
    }

    rtype_op: coverpoint current_instruction.random_instruction.rtype.func iff (check_instr_type(
        current_instruction.random_instruction
    ) == R_TYPE) {
      bins SLL = {RTYPE_FUNC_SLL};
      bins SRL = {RTYPE_FUNC_SRL};
      bins SRA = {RTYPE_FUNC_SRA};
      bins ADD = {RTYPE_FUNC_ADD};
      bins ADDU = {RTYPE_FUNC_ADDU};
      bins SUB = {RTYPE_FUNC_SUB};
      bins SUBU = {RTYPE_FUNC_SUBU};
      bins AND = {RTYPE_FUNC_AND};
      bins OR = {RTYPE_FUNC_OR};
      bins XOR = {RTYPE_FUNC_XOR};
      bins SEQ = {RTYPE_FUNC_SEQ};
      bins SNE = {RTYPE_FUNC_SNE};
      bins SLT = {RTYPE_FUNC_SLT};
      bins SGT = {RTYPE_FUNC_SGT};
      bins SLE = {RTYPE_FUNC_SLE};
      bins SGE = {RTYPE_FUNC_SGE};
      bins SLTU = {RTYPE_FUNC_SLTU};
      bins SGTU = {RTYPE_FUNC_SGTU};
      bins SLEU = {RTYPE_FUNC_SLEU};
      bins SGEU = {RTYPE_FUNC_SGEU};
      bins illegal = default;
    }

    jtype_op: coverpoint current_instruction.random_instruction.jtype.opcode iff (check_instr_type(
        current_instruction.random_instruction
    ) == J_TYPE) {
      bins J = {JTYPE_OPCODE_J};
      bins JAL = {JTYPE_OPCODE_JAL};
      bins BEQZ = {JTYPE_OPCODE_BEQZ};
      bins BNEZ = {JTYPE_OPCODE_BNEZ};
    }

    itype_rs1: coverpoint current_instruction.random_instruction.itype.rs1 iff (check_instr_type(
        current_instruction.random_instruction
    ) == I_TYPE) {
      bins r0 = {0}; bins r1 = default;
    }

    itype_rd: coverpoint current_instruction.random_instruction.itype.rd iff (check_instr_type(
        current_instruction.random_instruction
    ) == I_TYPE) {
      bins r0 = {0}; bins r1 = default;
    }

    itype_imm: coverpoint current_instruction.random_instruction.itype.imm iff (check_instr_type(
        current_instruction.random_instruction
    ) == I_TYPE) {
      bins positive = {[0 : $]}; bins negative = {[$ : -1]};
    }

    rtype_rs1: coverpoint current_instruction.random_instruction.rtype.rs1 iff (check_instr_type(
        current_instruction.random_instruction
    ) == R_TYPE) {
      bins r0 = {0}; bins r1 = default;
    }

    rtype_rs2: coverpoint current_instruction.random_instruction.rtype.rs2 iff (check_instr_type(
        current_instruction.random_instruction
    ) == R_TYPE) {
      bins r0 = {0}; bins r1 = default;
    }

    rtype_rd: coverpoint current_instruction.random_instruction.rtype.rd iff (check_instr_type(
        current_instruction.random_instruction
    ) == R_TYPE) {
      bins r0 = {0}; bins r1 = default;
    }

    jtype_imm: coverpoint current_instruction.random_instruction.jtype.imm iff (check_instr_type(
        current_instruction.random_instruction
    ) == J_TYPE) {
      bins positive = {[0 : $]}; bins negative = {[$ : -1]};
    }

    i_cross_rs1: cross itype_op, itype_rs1;
    i_cross_rd: cross itype_op, itype_rd;
    i_cross_imm: cross itype_op, itype_imm;

    r_cross_rs1: cross rtype_op, rtype_rs1;
    r_cross_rs2: cross rtype_op, rtype_rs2;
    r_cross_rd: cross rtype_op, rtype_rd;

    j_cross_imm: cross jtype_op, jtype_imm;

  endgroup : Covergroup_DLX

  // Constructor
  function new(string name = "Class_DLX_CoverageTracker", uvm_component parent = null);
    super.new(name, parent);
    // Instantiate the covergroup
    Covergroup_DLX = new();
  endfunction

  /*
  * FUNCTIONAL COVERAGE UTILITY FUNCTIONS
  * */
  // Start coverage tracking
  virtual function void coverageStart();
    Covergroup_DLX.start();
  endfunction

  // Stop coverage tracking
  virtual function void coverageStop();
    Covergroup_DLX.stop();
  endfunction

  // Sample coverage at current time
  virtual function void coverageSample(Class_DLX_BaseSeqItem current_instruction);
    Covergroup_DLX.sample(current_instruction);
  endfunction

  // Return coverage
  virtual function real coverageGet();
    return Covergroup_DLX.get_inst_coverage();
  endfunction


  /*
  * BUILD PHASE: Create instance of Analysis Port
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // coverage off b

    // Get interface from config DB
    if (!uvm_config_db#(virtual Iface_DLX #(
            .PC_SIZE(PC_SIZE),
            .IR_SIZE(IR_SIZE)
        ))::get(
            this, "", "dlx_dut_iface", dlx_dut_iface
        )) begin
      `uvm_fatal("[COVERAGE TRACKER]", "Failed to get DUV interface")
    end

    // coverage on b

    // Create analysis port
    analysis_port_imp = new("analysis_port_imp", this);
  endfunction : build_phase

  /*
  * WRITE: When Monitor sends a Sequence Item to the Scoreboard and Coverage
  * component, we sample coverage!
  * */
  // NOTE: Superclass uvm_subscriber's write() method has argument name 't',
  //  so it enforces subclasses argument names!
  // NOTE: Wrong to call super.write() as uvm_subscriber class defines write()
  //  method as PURE virtual, meaning only child classes have to give it an
  //  implementation!
  virtual function void write(Class_DLX_BaseSeqItem t);
    // super.write(t);

    // Sample coverage passing in the current Sequence Item broadcasted from
    // Monitor
    coverageSample(t);

  endfunction

  /*
  * REPORT PHASE: Report coverage at end of simulation (phase)
  * */
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);
    // coverage off bcs
    `uvm_info("BLUE", $sformatf(
              "********** [COVERAGE TRACKER] **********\nFunctional Coverage: %.2f%%", coverageGet()
              ), UVM_MEDIUM);
    // coverage off bcs
  endfunction : report_phase

endclass

`endif  // CLASS_DLX_COVERAGETRACKER_SVH
