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
// NOTE: Here test_runs is the number of times the Test Class run_phase() will execute its function.
int test_runs = 10;

// Custom Report Server for cleaner messages
`include "Class_CustomReportServer.svh"

/* Include Sequences headers */
// Base Sequence, Sequence Items, Constraints, Policies already included here
`include "Sequences/Class_DLX_RandomProgram_Sequence.svh"
`include "Sequences/Class_DLX_Initialization_Sequence.svh"
`include "Sequences/Class_DLX_FinalStore_Sequence.svh"
// `include "Class_DLX_Backdoor.svh"
/* Include other testbench headers */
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

  /*************************
    * GLOBAL CLOCK PROCESS *
    ************************/

  /**
    * Clock Generation Process
    */
  bit globalClk;
  always begin : PROC_ClockGen
    #(CLKPERIOD / 2) globalClk <= ~globalClk;
  end : PROC_ClockGen

  /***********************************************************
   * GLOBAL RESET AND SYNCHRONIZED PROGRAM EXECUTION PROCESS *
   ***********************************************************/

  // Active low global reset
  bit   globalRst_n;
  // Event for signaling that the current program has been loaded into IRAM by Driver.
  uvm_event event_random_program_loaded;
  // Event for signaling that the DUV has  finished executing the currently loaded program.
  uvm_event event_program_finished_execution;
  // Event for signaling that Monitor can start sniffing transaction on the DUV interface.
  uvm_event event_monitor_start_sniff;

  /**
   * Process to handle program execution:
   *  Synchronizes components
   */
  initial begin : PROC_ProgramExecution
    $display("[%0t] DEBUG: PROC_ProgramExecution started", $time);

    /* Before doing anything else, create events and pass them to components via UVM DB */
    event_random_program_loaded = new("event_random_program_loaded");
    uvm_config_db#(uvm_event)::set(null, "*", "event_random_program_loaded", event_random_program_loaded);
    event_monitor_start_sniff = new("event_monitor_start_sniff");
    uvm_config_db#(uvm_event)::set(null, "*", "event_monitor_start_sniff", event_monitor_start_sniff);
    event_program_finished_execution = new("event_program_finished_execution");
    uvm_config_db#(uvm_event)::set(null, "*", "event_program_finished_execution", event_program_finished_execution);

    /* DUV Reset handling */
    // Immediately assert reset
     globalRst_n <= 1'b0;

    /* Initialize CPU Model before Driver starts */
    global_handle = cpu_create();
    cpu_reset(global_handle);
    // Pass CPU handle for current program to components
    uvm_config_db#(chandle)::set(null, "", "global_handle", global_handle);

    /* Multiple programs (Sequences) execution loop */
    forever begin

      `DEBUG("Dentro forever begin")

      /* DUV is in Reset state here */

      // Wait for Driver to load current program into IRAM Memory
      event_random_program_loaded.wait_ptrigger();
      event_random_program_loaded.reset();
      `uvm_info("RED", "[TB TOP] Program loaded into IRAM", UVM_MEDIUM)

      /* Run Golden C Model in sync with DUV by waiting a CC at each operation */

      // De-assert reset to make DUV begin executing the program
      #(CLKPERIOD) globalRst_n <= 1'b1;

      // While the program is executing, signal Monitor to sniff transactions
      event_monitor_start_sniff.trigger();

      // Run program on Golden Model:
      for (int i = 0; i < IRAM_DEPTH; i++) begin
        // FIXME: Might be required to be after cpu_...
        // Wait one CC for the current instruction to execute on the DUV and
        // propagate its results to registers.
        // Load and execute the current instruction on the Golden Model.
        // if(i >= 3) begin
          // DEBUG:
        //`uvm_info("IRAM", $sformatf("Loading at %d = 0x%0h", i, dlx_toplevel.DLX_inst.bind_inst_IR.IR), UVM_LOW)
        // cpu_load_instr(global_handle, i, dlx_toplevel.DLX_inst.bind_inst_IR.IR);
        // DEBUG:
        #(CLKPERIOD);
        `uvm_info("BLUE", "Golden C Model pipeline status:", UVM_MEDIUM)
        //cpu_get_iram_location_data(global_handle, i);
        cpu_step(global_handle);
        //end
      end

      /* Program finished executing here both on DUV and Golden Model */

      // DEBUG:
      `uvm_info("RED", "[TOP TESTBENCH]", UVM_MEDIUM)
      print_dram(dlx_toplevel.DLX_inst.DRAM_I.DRAM_mem);
      print_model_dram(global_handle);
      print_model_iram(global_handle);

      // Assert reset again before signaling to Driver to load the next program
      globalRst_n <= 1'b0;

      // Signal Test that program finished execution and the next one can be loaded
      event_program_finished_execution.trigger();

      // Reset all events before next program loading iteration
      // #1; // wait to ensure Driver, Test and Monitor have started waiting
      // event_random_program_loaded.reset();
      // event_monitor_start_sniff.reset();
      // event_program_finished_execution.reset();

    end

  end : PROC_ProgramExecution


  /*****************************************
    * INTERFACES AND WRAPPER INSTANTIATION *
    ****************************************/

  /*** DUV Interface and Wrapper instantiation ***/
  // DUV Input/Output interface
  Iface_DLX #(
    .PC_SIZE(PC_SIZE),
    .IR_SIZE(IR_SIZE)
  ) dlx_dut_iface (
    // Inputs
    .Clk (globalClk),
    .nRst(globalRst_n)
  );

  // DUV plug-and-play instantiation
  Module_DLX_Wrapper #(
      .IR_SIZE(IR_SIZE),
      .PC_SIZE(PC_SIZE)
  ) dlx_toplevel (  // WARN: PARSER COMMENT, DO NOT CHANGE/REMOVE
      .dlx_iface(dlx_dut_iface)
  );


  /*** Probe Interfaces instantiation and bind ***/

  // Use a Probe interface to access internal IR DUV signal.
  bind dlx_toplevel.DLX_inst Iface_Probe_IR bind_inst_IR (
      .IR(IR)
  );

  // Use another Probe interface to access IRAM contents (to be filled with random program)
  bind dlx_toplevel.DLX_inst.IRAM_I Iface_Probe_IRAM bind_inst_IRAM (
      .IRAM_mem       (IRAM_mem),
      .FIRMWARE_LOADED(FIRMWARE_LOADED)
  );

  // Use a third interface to access DRAM signals
  bind dlx_toplevel.DLX_inst.DRAM_I Iface_Probe_DRAM bind_inst_DRAM (
      .DRAM_mem(DRAM_mem)
  );


  /*******************************************
    *  GLOBAL SINGLE-TIME SIMULATION PROCESS  *
    *******************************************/

  initial begin : PROC_GlobalSimulation  // fault simulation-independent

    /* TERMINAL AND BASH INTERACTION */
    // Install custom report server used by UVM macros for cleaner messages
    static Class_CustomReportServer dlx_custom_report_server = new();
    uvm_report_server::set_server(dlx_custom_report_server);

    `uvm_info("RED", $sformatf("[%0t] DEBUG: PROC_GlobalSimulation started", $time), UVM_MEDIUM);

    /* Override number of Test runs to generate if specified from cmdline */
    // coverage off b
    if ($value$plusargs("NUM_TESTS=%d", test_runs)) begin
        `uvm_info("TB TOP", $sformatf("NUM_TESTS set to %0d from cmdline", test_runs),
                  UVM_MEDIUM)
    end
    // coverage on b

    /* PASS UVM DB VARIABLES TO UVM COMPONENTS VIA UVM DB */
    // Store number of test runs to pass it to Test Class
    uvm_config_db#(int)::set(null, "*", "TEST_RUNS", test_runs);

    // Pass Virtual DUV interface handle down to every component
    uvm_config_db#(virtual Iface_DLX #(
      .IR_SIZE(IR_SIZE), .PC_SIZE(PC_SIZE)
    ) )::set(
        null, "*", "dlx_dut_iface", dlx_dut_iface);

    // Pass Virtual IR Probe interface Handle to Test->Environment->Agent->Monitor
    uvm_config_db#(virtual Iface_Probe_IR)::set(null, "*", "dlx_ir_iface", dlx_toplevel.DLX_inst.bind_inst_IR);

    // Pass Virtual IRAM Probe interface Handle to Test->Environment->Agent->Driver
    uvm_config_db#(virtual Iface_Probe_IRAM)::set(null, "*", "dlx_iram_iface", dlx_toplevel.DLX_inst.IRAM_I.bind_inst_IRAM);

    // Pass Virtual DRAM Probe interface Handle to Test->Environment->Scoreboard
    uvm_config_db#(virtual Iface_Probe_DRAM)::set(null, "*", "dlx_dram_iface", dlx_toplevel.DLX_inst.DRAM_I.bind_inst_DRAM);

    `uvm_info("GREEN", $sformatf("[%0t] DEBUG: All config_db::set() calls done", $time), UVM_MEDIUM)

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
    `uvm_info("GREEN", $sformatf("[%0t] DEBUG: About to call run_test(Class_DLX_Test)", $time), UVM_MEDIUM)
    // Running single-time fault-free simulation test...
    run_test("Class_DLX_Test");


`endif  // FAULT_INJECTION_CAMPAIGN


  end : PROC_GlobalSimulation

endmodule

