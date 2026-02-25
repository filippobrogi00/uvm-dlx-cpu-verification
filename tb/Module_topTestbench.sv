// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`timescale 1ns / 1ns

/*
* TOP LEVEL TESTBENCH: All components get instantiated inside this top-level
* module
* */

// Import C functions to communicate with Bash run.sh script
import "DPI-C" function string getenv(input string name);

// Standard UVM packages for UVM macros and functions
`include "uvm_macros.svh"
import uvm_pkg::*;

// Constants package
`include "pkg_constants.svh"
import pkg_const::*;

// DUV Golden C Model package
`include "pkg_golden.svh"
import pkg_goldenmodel::*;

// Number of sequence items to generate (default value, can be overridden via
// cmdline).
// NOTE: Here numSeqItems is the number of instructions of randomly-generated test programs!
int numSeqItems = 10;

// Custom Report Server for cleaner messages
`include "Class_SimpleReportServer.svh"

// Testbench Class files
`include "Class_DLX_Sequence.svh"  // Sequence, Sequence Items, Constraints, Policies already included here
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

  /******************************
    * CLOCK AND RESET PROCESSES *
    *****************************/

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
  uvm_event event_random_program_loaded;
  uvm_event event_monitor_start_sniff;
  initial begin : PROC_ResetDUT
    // Before doing anything else, create events and pass them to components
    // via UVM DB
    event_random_program_loaded = new("event_random_program_loaded");
    uvm_config_db#(uvm_event)::set(null, "*", "event_random_program_loaded", event_random_program_loaded);
    event_monitor_start_sniff = new("event_monitor_start_sniff");
    uvm_config_db#(uvm_event)::set(null, "*", "event_monitor_start_sniff", event_monitor_start_sniff);

    globalRst_n <= 1'b1;  // reset not active
    #(CLKPERIOD * 10) globalRst_n <= 1'b0;  // assert after 10 CCs
    /*  Wait until firmware is loaded by the testbench */
    event_random_program_loaded.wait_trigger();
    globalRst_n <= 1'b1;  // DUV now ready to operate
    /* Signal Monitor to start sniffing for memory operations. */
    event_monitor_start_sniff.trigger();
  end : PROC_ResetDUT

  /*************************
   * INTERNAL DUV STROBING *
   *************************/

  /* Internal DUV signals */
  logic      [PC_SIZE-1:0] DLX_PC;
  logic      [IR_SIZE-1:0] DLX_IR;
  iram_mem_t               DLX_IRAM;
  logic                    DLX_FIRMWARE_LOADED;
  dram_mem_t               DLX_DRAM;

  always_comb begin : PROC_MemoryStrobe
    // IRAM
    assign DLX_IRAM = dlx_toplevel.DLX_inst.IRAM_I.IRAM_mem;
    assign DLX_FIRMWARE_LOADED = dlx_toplevel.DLX_inst.IRAM_I.FIRMWARE_LOADED;
    // DRAM
    assign DLX_DRAM = dlx_toplevel.DLX_inst.DRAM_I.DRAM_mem;
  end : PROC_MemoryStrobe

  /**
   * Internal strobe process for getting new PC and IR at every CC.
   */
  always_ff @(globalClk) begin : PROC_StrobePCIR
    /* Get new values of internal signals */
    DLX_PC <= dlx_toplevel.DLX_inst.bind_inst_PCIR.PC;
    DLX_IR <= dlx_toplevel.DLX_inst.bind_inst_PCIR.IR;
  end : PROC_StrobePCIR

  /*********************
   * PROGRAM EXECUTION *
   *********************/
  /**
   * Process to handle program execution:
   *  Synchronizes components
   */
  initial begin : PROC_ProgramExecution
    int unsigned program_size;

    // Wait for the program to be loaded
    event_random_program_loaded.wait_trigger();
    if (!uvm_config_db#(int unsigned)::get(null, "", "PROGRAM_SIZE", program_size)) begin
      `uvm_fatal("Module_topTestbench", "Could not get PROGRAM_SIZE variable from UVM DB!")
    end


    // Initialize CPU Model
    global_handle = cpu_create();
    cpu_reset(global_handle);

    /* Execute one DUV CPU instruction and the corresponding C model */
    for (int i = 0; i < program_size - 1; i++) begin
      // Wait one CC to let current instruction execute
      #(CLKPERIOD);
      // Make the golden C model execute the next instruction
      // in order to be in sync with the DUV CPU.
      cpu_load_instr(global_handle, i, DLX_IR);
      cpu_step(global_handle);
    end

  end : PROC_ProgramExecution


  /*********************************************
    * DUV INTERFACES AND WRAPPER INSTANTIATION *
    ********************************************/
  /* Interfaces instantiation */
  // NOTE: () parenthesis after iface name needed because these are modules!
  // Input/Output DUV interface
  Iface_DLX #(
      .IR_SIZE(IR_SIZE),
      .PC_SIZE(PC_SIZE)
  ) dlx_dut_iface (
      .Clk (globalClk),
      .nRst(globalRst_n)
  );

  // IRAM interface handle to be passed to Driver for accessing IRAM
  Iface_Probe_IRAM dlx_iram_iface (
      ._IRAM_mem       (DLX_IRAM),
      ._FIRMWARE_LOADED(FIRMWARE_LOADED)
  );

  // DRAM interface handle to be passed to Driver for accessing DRAM
  Iface_Probe_DRAM dlx_dram_iface (._DRAM_mem(DLX_DRAM));


  // DUV plug-and-play instantiation
  Module_DLX_Wrapper #(
      .IR_SIZE(IR_SIZE),
      .PC_SIZE(PC_SIZE)
  ) dlx_toplevel (  // WARN: PARSER COMMENT, DO NOT CHANGE/REMOVE
      .dlx_iface(dlx_dut_iface)
  );


  /*******************************************
    *  GLOBAL SINGLE-TIME SIMULATION PROCESS  *
    *******************************************/

  initial begin : PROC_GlobalSimulation  // fault simulation-independent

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
      .IR_SIZE(IR_SIZE), .PC_SIZE(PC_SIZE)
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
      uvm_config_db#(string)::set(null, "*", "current_fault", current_fault);
      uvm_config_db#(int)::set(null, "*", "current_inj_value", current_inj_value);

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
    run_test("Class_DLX_Test");


`endif  // FAULT_INJECTION_CAMPAIGN


  end : PROC_GlobalSimulation

endmodule

