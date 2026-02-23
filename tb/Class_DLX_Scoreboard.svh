// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_SCOREBOARD_SVH
`define CLASS_DLX_SCOREBOARD_SVH

/**********************
 * DPI-C GOLDEN MODEL *
 **********************/
typedef struct packed {
  int usigned instr;
  int unsigned nextPC;
  byte [64] instr_str;
} pipeFetch_t;

typedef enum {
  nop,
  jump,
  jump_link,
  eqz,
  neqz
} jump_t;

typedef struct packed {
  int unsigned rs1_val;
  int unsigned rs2_val;
  byte unsigned rd;
  int unsigned imm;

  shortint unsigned ALU_opcode;
  jump_t  jmp_eqz_neqz;
  bit     writeRF;
  bit     useImm;
  bit     writeMem;
  bit     readMem;

  // Propagate old signals
  int unsigned nextPC;

  // Extra
  char [64] instr_str;
} pipeDecode_t;

typedef struct{
  // New signals to feed the next steps
  int unsigned  ALU_out; // It can be:
                        //  the address for MEM
                        //  the new PC
                        //  output of a computation
  bit   jump;   // If true PC = computedPC

  // Controls
  bit    writeRF;
  bit    writeMem;
  bit    readMem;

  // Propagate old signals
  int unsigned nextPC;
  int unsigned rs2_val;   // To be used as DRAM_data
  byte  rd;

  // Extra
  char [64] instr_str;
} pipeEx_t;

typedef struct{
  // New signals to feed the next steps
  int unsigned DRAM_out;

  // Controls
  bit  writeRF;
  bit  readMem;
  bit  jump;     // If true PC = computedPC

  // Propagate old signals
  int unsigned ALU_out;
  int unsigned nextPC;
  byte  rd;

  // Extra
  char [64] instr_str;

} pipeMem_t;


import "DPI-C" context function pipeFetch_t* instruction_fetch(chandle handle);
import "DPI-C" context function pipeDecode_t* instruction_decode(chandle handle, pipeFetch_t* pipeFetch);
import "DPI-C" context function pipeEx_t* instruction_exe(chandle handle, pipeDecode_t* pipeDecode);
import "DPI-C" context function pipeMem_t* instruction_mem(chandle handle, pipeEx_t *pipeEx);
import "DPI-C" context function void instruction_WB(chandle handle, pipeMem_t *pipeMem);




/*
* SCOREBOARD :
  * Checks functionality of DUV
  * Receives Transaction-Level Objects via Analysis Port
  * Also implements Assertions so that it can compare the received
  * data items from the Monitor with the "golden model".
* */
class Class_DLX_Scoreboard extends uvm_scoreboard;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Scoreboard)
  // coverage on bcs

  /* Scoreboard class variables */
  int error;
`ifdef FAULT_INJECTION_CAMPAIGN
  string injected_fault;
  int injected_value;
`endif  // FAULT_INJECTION_CAMPAIGN

  // Constructor
  function new(string name = "Class_DLX_Scoreboard", uvm_component parent = null);
    super.new(name, parent);
    error = 0;

`ifdef FAULT_INJECTION_CAMPAIGN
    // Get current fault line and injected value from UVM DB variables set by top level
    uvm_config_db#(string)::get(null, "", "current_fault", injected_fault);
    uvm_config_db#(int)::get(null, "", "current_inj_value", injected_value);
`endif  // FAULT_INJECTION_CAMPAIGN
  endfunction

  // Analysis Port to receive data objects from other TB components
  uvm_analysis_imp #(Class_DLX_BaseSeqItem, Class_DLX_Scoreboard) analysis_port_imp;

  /*
  * BUILD PHASE: Create instance of Analysis Port
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Instance the Analysis Port
    analysis_port_imp = new("analysis_port_imp", this);
  endfunction : build_phase


  /*
  * WRITE FUNCTION :
    * Monitor sends via Analysis Port a complete transaction to the Scoreboard
    * Here we re-compute the Expected Result and check it against DUTs'
  * */
  virtual function void write(Class_DLX_BaseSeqItem dlx_seqitem);

    /****************************************
     * Expected Result variables declaration *
     *****************************************/




    /********************************************
     * Calculate expected results (Golden Model) *
     *********************************************/




    /******** Mimicking logic ********/
    // NOTE: Disable coverage

`ifdef FAULT_INJECTION_CAMPAIGN
    // TODO:
`else

`endif

    /*************************************************
    * Compare Expected vs DUV (compare NBITS fields) *
    **************************************************/
    // Print current item with type of class
    `uvm_info("GREEN", $sformatf("Current item: %s", dlx_seqitem.get_name()), UVM_MEDIUM)
    dlx_seqitem.print();

    // S1_REG_NPC_OUT Comparison
    assert (Expected_S1_REG_NPC_OUT ==? dlx_seqitem.S1_REG_NPC_OUT) begin
      // coverage off b
      `uvm_info("GREEN", "PC OK!", UVM_MEDIUM);
      // coverage on b
    end else begin
      // coverage off b
      error++;
      `uvm_info("RED", $sformatf(
                "PC mismatch: expected 0x%0h, got 0x%0h",
                Expected_S1_REG_NPC_OUT,
                dlx_seqitem.S1_REG_NPC_OUT
                ), UVM_MEDIUM);
      // coverage on b
    end

  endfunction : write

  /*
	* REPORT PHASE:
		* Update error count after simulation cycle, and, if fault-simulating,
	  * save the current fault and injected value to file
	*/
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    if (error > 0) begin
      // coverage off b

      `uvm_info("RED", $sformatf("Found %d errors", error), UVM_MEDIUM);

`ifdef FAULT_INJECTION_CAMPAIGN
      // Stop fault simulation on error throwing UVM_ERROR
      save_current_fault_to_file(injected_fault, injected_value, 1);
      `uvm_error("SCOREBOARD", "[SCOREBOARD] ========== FAULT SIMULATION ENDED ==========")
`endif  // FAULT_INJECTION_CAMPAIGN

      // coverage on b
    end else begin

`ifdef FAULT_INJECTION_CAMPAIGN
      save_current_fault_to_file(injected_fault, injected_value, 0);
`endif  // FAULT_INJECTION_CAMPAIGN

      `uvm_info("GREEN", "No error found", UVM_MEDIUM);

    end
  endfunction


endclass


`endif  // CLASS_DLX_SCOREBOARD_SVH
