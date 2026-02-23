// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

/*
* TOP LEVEL TESTBENCH: All components get instantiated inside this top-level
* module
* */

// // Import C functions to communicate with Bash run.sh script
import "DPI-C" function string getenv(input string name);

// Standard UVM packages for UVM macros and functions
`include "uvm_macros.svh"
import uvm_pkg::*;

// Constants package
`include "pkg_constants.svh"
import pkg_const::*;
// Timescale is CLKPERIOD/2 = 1ns
// NOTE: Both "timeunit" (unit of time for delays) and "timeprecision",
// simulation time-steps
`timescale 1ns / 1ns


// Number of sequence items to generate (default value, can be overridden via
// cmdline).
// NOTE: Here numSeqItems is the number of instructions of randomly-generated test programs!
int numSeqItems = 10;

// Custom Report Server for cleaner messages
`include "Class_SimpleReportServer.svh"

// Testbench Class files
`include "Class_DLX_Sequence.svh"  // Child classes already included here
// `include "Class_DLX_Backdoor.svh"
`include "Class_DLX_Driver.svh"
`include "Class_DLX_Monitor.svh"
`include "Class_DLX_Agent.svh"
`include "Class_DLX_CoverageTracker.svh"
`include "Class_DLX_Scoreboard.svh"
`include "Class_DLX_Environment.svh"
`include "Class_DLX_Test.svh"


module Module_topTestbench;

`ifdef FAULT_INJECTION_CAMPAIGN

  /* FAULT INJECTION RELATED VARIABLES */
  int    faultsim_cycle = 0;
  int    faults_file_fd;
  string faults_file_name;
  string current_fault_line;  // raw line
  string current_fault;  // fault hierarchy extracted from current line
  int    current_inj_value;  // currently injected value for the fault
  /* FAULT COVERAGE RELATED VARIABLES */
  int    local_detected;  // to store "detected" UVM DB variable
  string current_fault_is_detected;  // "DETECTED" if detected, "UNDETECTED" otherwise
  int    classified_faults_fd;  // file descriptor
  string classified_faults_file_name;

`endif  // FAULT_INJECTION_CAMPAIGN

  /****************************
    * CLOCK AND RESET PROCESSES *
    ****************************/

  /**
    * Clock Generation Process
    */
  bit globalClk;
  always begin : PROC_ClockGen
    #(CLKPERIOD / 2) globalClk <= ~globalClk;
  end : PROC_ClockGen

  /**
    * Reset process (DUV has active low reset!)
    */
  bit   globalRst_n;
  event random_program_loaded;
  initial begin : PROC_ResetDUT
    globalRst_n <= 1'b1;  // reset not active
    #(CLKPERIOD * 10) globalRst_n <= 1'b0;  // assert after 10 CCs
    wait (random_program_loaded.triggered);  // wait until firmware is loaded by the testbench
    globalRst_n <= 1'b1;  // DUV now ready to operate
  end : PROC_ResetDUT

  /**
   * Process to know when the CPU has finished executing the program
   */
  initial begin : PROC_ProgramExecution
    int unsigned program_size;
    uvm_config_db#(int unsigned)::get(null, "", "PROGRAM_SIZE", program_size);

    // Wait for the program to be loaded
    wait (random_program_loaded.triggered);
    // Wait for the program to fully execute
    #(CLKPERIOD * program_size);
    // Signal Monitor to start sniffing for memory operations.
    ->monitor_start_sniff;
  end : PROC_ProgramExecution

  /*************************
   * INTERNAL DUV STROBING *
   *************************/

  /* Internal DUV signals */
  logic      [PC_SIZE-1:0] DLX_PC;
  logic      [IR_SIZE-1:0] DLX_IR;
  iram_mem_t               DLX_IRAM;
  logic                    DLX_FIRMWARE_LOADED;

  always_comb begin : PROC_StrobeIRAM
    // assign DLX_PC = dlx_toplevel.DLX_inst.bind_inst_PCIR.PC;
    // assign DLX_IR = dlx_toplevel.DLX_inst.bind_inst_PCIR.IR;
    assign DLX_IRAM = dlx_toplevel.DLX_inst.bind_inst_IRAM.IRAM_mem;
    assign DLX_FIRMWARE_LOADED = dlx_toplevel.DLX_inst.bind_inst_IRAM.FIRMWARE_LOADED;
  end : PROC_StrobeIRAM

  /**
   * Internal strobe process for getting new PC and IR at every CC.
   */
  always_ff @(globalClk) begin : PROC_StrobePCIR
    /* Get new values of internal signals */
    DLX_PC <= dlx_toplevel.DLX_inst.bind_inst_IR.PC;
    DLX_IR <= dlx_toplevel.DLX_inst.bind_inst_IR.IR;

    /* Update corresponding UVM DB variables to let submodules access register fields */
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "opcode", DLX_IR[31:26]);
    // I-TYPE
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "itype_rs1", DLX_IR[25:21]);
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "itype_rd", DLX_IR[20:16]);
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "itype_imm", DLX_IR[15:0]);
    // R-TYPE
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "rtype_rs1", DLX_IR[25:21]);
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "rtype_rs2", DLX_IR[20:16]);
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "rtype_rd", DLX_IR[15:11]);
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "rtype_func", DLX_IR[10:0]);
    // J-TYPE
    uvm_config_db#(REG_FIELD_SIZE)::set(null, "*", "jtype_imm", DLX_IR[25:0]);
  end : PROC_StrobePCIR

  /*********************************************
    * DUV INTERFACES AND WRAPPER INSTANTIATION *
    ********************************************/
  /* Interfaces instantiation */
  // NOTE: () parenthesis after iface name needed because these are modules!
  // Input/Output DUV interface
  Iface_DLX #(
      .IR_SIZE             (IR_SIZE),
      .REG_FIELD_SIZE      (REG_FIELD_SIZE),
      .ITYPE_IMM_FIELD_SIZE(ITYPE_IMM_FIELD_SIZE),
      .JTYPE_IMM_FIELD_SIZE(JTYPE_IMM_FIELD_SIZE),
      .RF_REGBITS          (RF_REGBITS),
      .RF_NUMREGS          (RF_NUMREGS)
  ) dlx_dut_iface (
      .CLK (globalClk),
      .nRST(globalRst_n)
  );

  // IRAM interface handle to be passed to Driver for accessing IRAM
  Iface_Probe_IRAM dlx_iram_iface (
      ._IRAM_mem       (DLX_IRAM),
      ._FIRMWARE_LOADED(FIRMWARE_LOADED)
  );


  // DUV plug-and-play instantiation
  Module_DLX_Wrapper #(
      .IR_SIZE             (IR_SIZE),
      .REG_FIELD_SIZE      (REG_FIELD_SIZE),
      .ITYPE_IMM_FIELD_SIZE(ITYPE_IMM_FIELD_SIZE),
      .JTYPE_IMM_FIELD_SIZE(JTYPE_IMM_FIELD_SIZE),
      .RF_REGBITS          (RF_REGBITS),
      .RF_NUMREGS          (RF_NUMREGS)
  ) dlx_toplevel (  // WARN: PARSER COMMENT, DO NOT CHANGE/REMOVE
      .dlx_iface(dlx_dut_iface)
  );


  /*******************************************
    *  GLOBAL SINGLE-TIME SIMULATION PROCESS  *
    *******************************************/

  initial begin : PROC_GlobalSimulation  // fault simulation-independent

    Class_DLX_Test test;

    /* TERMINAL AND BASH INTERACTION */
    // Install custom report server used by UVM macros for cleaner messages
    // static Class_SimpleReportServer dlx_simple_report_server = new();
    // uvm_report_server::set_server(dlx_simple_report_server);

    /* Override number of Sequence Items to generate if specified from cmdline */
    // Check if parameter was specified (numSeqItems overridden with user-specified value)
    // coverage off b
    if ($value$plusargs("NUM_SEQITEMS=%d", numSeqItems)) begin

      // Check that a STORE instruction can be appended at the end of the
      // program for each CPU register.
      if (numSeqItems > IRAM_DEPTH - DLX_CPU_NUMREGS) begin
        `uvm_fatal(
            "TB TOP",
            "Too many instructions specified! Resulting program would not fit into Instruction Memory!")
      end else begin
        `uvm_info("TB TOP", $sformatf("NUM_SEQITEMS set to %0d from cmdline", numSeqItems),
                  UVM_MEDIUM)
      end

    end
    // coverage on b

    /* PASS UVM DB VARIABLES TO UVM COMPONENTS */
    // Store value into config DB for passing it to Sequence component (store
    // with scope "*")
    uvm_config_db#(int)::set(null, "*", "numSeqItems", numSeqItems);

    // Pass Virtual DUV interface handle down to components through Config Object
    uvm_config_db#(virtual Iface_DLX #(
      IR_SIZE, REG_FIELD_SIZE, ITYPE_IMM_FIELD_SIZE,
      JTYPE_IMM_FIELD_SIZE, RF_REGBITS, RF_NUMREGS
    ) )::set(
        null, "*", "dlx_dut_iface", dlx_dut_iface);

    // Pass Virtual IRAM interface Handle to Test->Environment->Agent->Driver
    uvm_config_db#(virtual Iface_Probe_IRAM)::set(null, "*", "dlx_iram_iface", dlx_iram_iface);


`ifdef FAULT_INJECTION_CAMPAIGN

    // Open faults file in read mode
    faults_file_name = getenv("ENVVAR_FAULT_LIST_FILE_TEMP");
    if (faults_file_name == "") begin
      `uvm_fatal("TOPLEVEL", "ENVVAR_FAULT_LIST_FILE_TEMP environment variable not set!");
      $finish;
    end

    faults_file_fd = $fopen(faults_file_name, "r");
    if (!(faults_file_fd)) begin
      `uvm_fatal("TOPLEVEL", $sformatf("Could not open faults file: %s", faults_file_name));
      $finish;
    end

    // Open output fault-classification file
    classified_faults_file_name = getenv("CLASSIFIED_FAULTS_FILE");
    if (classified_faults_file_name == "") begin
      `uvm_fatal("TOPLEVEL", "CLASSIFIED_FAULTS_FILE environment variable not set!");
      $finish;
    end

    classified_faults_fd = $fopen(classified_faults_file_name, "a");
    if (!(classified_faults_fd)) begin
      `uvm_fatal("TOPLEVEL", $sformatf("Could not open output file %s", classified_faults_file_name
                 ));
      $finish;
    end

    /**************************************************
      * FAULT INJECTION AND SIMULATION CAMPAIGN PROCESS *
      ***************************************************/

    // Get current fault from file if not eof
    while (!($feof(
        faults_file_fd
    ))) begin
      // Get first line from faults file
      $fgets(current_fault_line, faults_file_fd);

      // Parse current line and split it into fault + injected value
      $sscanf(current_fault_line, "%s %d", current_fault, current_inj_value);

      // Memorize both in shared UVM DB variables "current_fault" and "current_inj_value"
      uvm_config_db#(string)::set(null, "", "current_fault", current_fault);
      uvm_config_db#(int)::set(null, "", "current_inj_value", current_inj_value);

      // Log
      `uvm_info("BLUE", $sformatf("### Injecting fault: %s ###", current_fault), UVM_MEDIUM);
      `uvm_info("BLUE", $sformatf("### Fault sim cycle %0d ###", faultsim_cycle), UVM_MEDIUM);

      // Update fault simulation cycle
      faultsim_cycle++;

      // Run current fault simulation test
      // WARN: Do not put any code after test!
      run_test("Class_DLX_Test");

    end

    $fclose(faults_file_fd);
    $fclose(classified_faults_fd);

`else

    /**************************************
      * STANDARD (FAULT-FREE) SIMULATION  *
      *************************************/

    // Running single-time fault-free simulation test...
    // run_test("Class_DLX_Test");

    test = Class_DLX_Test::type_id::create("test");
    // Connect top level event to Driver event
    test.dlx_environment.dlx_agent.dlx_driver.random_program_loaded = random_program_loaded;
    run_test("test");


`endif  // FAULT_INJECTION_CAMPAIGN


  end : PROC_GlobalSimulation

endmodule

