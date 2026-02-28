// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_SCOREBOARD_SVH
`define CLASS_DLX_SCOREBOARD_SVH

`include "pkg_golden.svh"
import pkg_goldenmodel::*;

/**
* SCOREBOARD :
  * Checks functionality of DUV
  * Receives Transaction-Level Objects via Analysis Port
  * Also implements Assertions so that it can compare the received
  * data item from the Monitor with the "golden model".
* */
class Class_DLX_Scoreboard extends uvm_scoreboard;

  /* Factory */
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Scoreboard)
  // coverage on bcs

  /* Scoreboard class variables */
  int error;
  virtual Iface_Probe_DRAM dlx_dram_iface;
  virtual Iface_Probe_IR dlx_ir_iface;
  chandle global_handle;
  bit has_item;

  // STORE queue
  typedef struct {
    int unsigned elapsed_clocks;
    string mnemonic;
    reg_t duv_addr;
    reg_t duv_data;
    reg_t golden_addr;
    reg_t golden_data;
  } store_item_t;
  store_item_t store_queue[$];

  // Used to later calculate the percentage of DUV correct STOREs with respect to Golden Model
  int unsigned processed_packets = 0;



  // Constructor
  function new(string name = "Class_DLX_Scoreboard", uvm_component parent = null);
    super.new(name, parent);
    error = 0;

`ifdef FAULT_INJECTION_CAMPAIGN
    string injected_fault;
    int injected_value;

    // Fault injection campaign counters
    int unsigned total_transactions   = 0;  // Total transactions observed
    int unsigned detected_faults      = 0;  // Transactions where mismatchFlag was high
    bit          fault_detected_ever  = 0;  // Latched: was fault detected at any point?

    // Get current fault line and injected value from UVM DB variables set by top level
    uvm_config_db#(string)::get(this, "", "current_fault", injected_fault);
    uvm_config_db#(int)::get(this, "", "current_inj_value", injected_value);
`endif  // FAULT_INJECTION_CAMPAIGN
  endfunction

  // Analysis Port to receive data objects from other TB components
  uvm_analysis_imp #(Class_DLX_BaseSeqItem, Class_DLX_Scoreboard) analysis_port_imp;

  /*
  * BUILD PHASE: Create instance of Analysis Port
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Get DRAM virtual interface handle
    if (!uvm_config_db#(virtual Iface_Probe_DRAM)::get(
            this, "", "dlx_dram_iface", dlx_dram_iface
        )) begin
      `uvm_fatal("Scoreboard", "Could not get handle to DRAM interface!")
    end

    // Get IR virtual interface handle
    if (!uvm_config_db#(virtual Iface_Probe_IR)::get(this, "", "dlx_ir_iface", dlx_ir_iface)) begin
      `uvm_fatal("Scoreboard", "Could not get handle to IR interface!")
    end

    // Instance the Analysis Port
    analysis_port_imp = new("analysis_port_imp", this);
  endfunction : build_phase


  /*
  * WRITE FUNCTION :
    * Monitor sends via Analysis Port a STORE instruction.
    * Scoreboard checks if DUV's STORE result matches with that of the
    * golden C model.
  * */
  virtual function void write(Class_DLX_BaseSeqItem current_instr_packet);
    // mem[imm+rs1] <- rd

    /* Variables */
    // Current queue item for check
    store_item_t curr_item;
    // DUV
    reg_t        DUV_store_addr;
    reg_t        DUV_store_value;
    // Golden Model
    reg_t        GOLDEN_store_addr;
    reg_t        GOLDEN_store_value;

    // Get C Model global CPU handle for current program from UVM DB
    if (!uvm_config_db#(chandle)::get(this, "", "global_handle", global_handle)) begin
      `uvm_fatal("Scoreboard", "Could not get global handle from UVM DB!")
    end

    // Until the C model pipeline has not yet reached MEM stage,
    // memorize FETCH stage STORE instructions which are sniffed by Monitor.

    // Check if current instruction transaction packet is a STORE
    if (check_instr_type(
            dlx_ir_iface.IR
        ) == I_TYPE && dlx_ir_iface.IR.itype.opcode == ITYPE_OPCODE_SW) begin

      /* Get DUVs' STORE address and value from the DUV's DRAM memory */
      DUV_store_addr = current_instr_packet.random_instruction.itype.rs1 +
                     current_instr_packet.random_instruction.itype.imm;
      DUV_store_value = reg_t'(dlx_dram_iface.DRAM_mem[DUV_store_addr]);

      /* Get C Model STORE address and value */
      GOLDEN_store_addr = cpu_get_mem_access_addr(global_handle);
      GOLDEN_store_value = reg_t'(cpu_get_mem_access_data(global_handle));

      // For each STORE instruction, save the current (addr, value) pair into the STORE Queue
      store_queue.push_front({
                             0,
                             get_instr_mnemonic(current_instr_packet.random_instruction),
                             DUV_store_addr,
                             DUV_store_value,
                             GOLDEN_store_addr,
                             GOLDEN_store_value
                             });
    end

    // Check if oldest item is ready (2+ CCs elapsed)
    if (store_queue.size() > 0) begin
      // Peek at the oldest item
      if (store_queue[$].elapsed_clocks >= 2) begin
        curr_item = store_queue.pop_back();
        has_item  = 1;
      end
    end

`ifdef FAULT_INJECTION_CAMPAIGN
    // TODO:
    // when the fault is injected verify that the mismatch flag is high.
    // If it is high the fault is detected, we can go to the next fault
    // for each clock
    // check mismatchFlag
    // if is high fault detected

    /** ALL THE FOLLOWING CODE NEEDS TO BE `IFDEFd  FAULT_INJECTION_CAMPAIGN
     * 0) Define another DUV interface for the delayed DUV [ TOP TB ]
     * 1) Instantiate another DUV inside top tb and connect the wrapper to it [ TOP TB ]
     * 2) Create a delayed clock signal in the top tb to be delayed by some CCs (to be defined how many???) [ TOP TB ]
     * 3) Connect the delayed clock to the Lockstep DUV (delayed DUV) by using the delayed clock [ TOP TB ]
     * 4) Instantiate another Monitor to monitor the Lockstep DUV interface for transactions [ ENVIRONMENT ]
     * 5) Make each monitor send also an ID of sort inside the packet to differentiate them [ MONITOR ]
     * 5) Inside the scoreboard, compare the two most recent transactions, one coming from the original monitor,
     * and the other one from the lockstep-monitoring one.  [SBOREBOARD]
     * 6) Keep a counter to keep track of all transactions received and another for keeping the mismatchs, and
     * increment the fault_coverage_counter if the two packets mismatch. In every case, increment the total transaction count
     * (could maybe reuse the one already there)?
     * 7) Print fault coverage. Points 6 and 7 very much like Processes_packets and num_errors flow.
     *  */


    /***************************************************************************
     * FAULT INJECTION CAMPAIGN — mismatchFlag monitoring
     *
     * The lockstep comparator inside the DUV asserts mismatchFlag whenever the
     * outputs of the original pipeline and the (fault-injected) delayed shadow
     * pipeline diverge.  We sample it every transaction:
     *   - If it is ever high → the injected fault has been detected.
     *   - We latch fault_detected_ever so a single glitch is sufficient.
     *   - detected_faults counts every cycle the flag is asserted (diagnostic).
     ***************************************************************************/
    total_transactions++;

    if (current_instr_flag.mismatchFlag === 1'b1) begin
      detected_faults++;
      if (!fault_detected_ever) begin
        fault_detected_ever = 1;
        `uvm_info("FAULT_INJECTION",
          $sformatf("[FAULT DETECTED] mismatchFlag asserted at transaction %0d | fault: %s | injected value: %0d",
                    total_transactions, injected_fault, injected_value),
          UVM_MEDIUM)
      end
    end

    // Publish detection status so the test/environment can act on it
    uvm_config_db#(bit)::set(null, "*", "fault_detected", fault_detected_ever);
    uvm_config_db#(int unsigned)::set(null, "*", "total_transactions",  total_transactions);
    uvm_config_db#(int unsigned)::set(null, "*", "detected_faults",     detected_faults);


`else

`endif

    /**************************************************
    * Compare Expected vs DUV store address and value *
    ***************************************************/

    // Compare only if a STORE operation was taken from the list at the current cycle
    if (has_item == 1) begin

      // Print current STORE being checked
      `uvm_info("GREEN", $sformatf("Currently compared STORE: %s", curr_item.mnemonic), UVM_MEDIUM)

      // Compare STORE Address
      assert (curr_item.duv_addr ==? curr_item.golden_addr) begin
        // coverage off b
        `uvm_info("GREEN", "Address OK!", UVM_MEDIUM);
        // coverage on b
      end else begin
        // coverage off b
        error++;
        `uvm_info(
            "RED", $sformatf(
            "Address mismatch: expected 0x%0h, got 0x%0h", curr_item.golden_addr, curr_item.duv_addr
            ), UVM_MEDIUM);
        // coverage on b
      end

      // Compare STOREd value
      assert (curr_item.duv_data ==? curr_item.golden_data) begin
        // coverage off b
        `uvm_info("GREEN", "Value OK!", UVM_MEDIUM);
        // coverage on b
      end else begin
        // coverage off b
        error++;
        `uvm_info(
            "RED", $sformatf(
            "Value mismatch: expected 0x%0h, got 0x%0h", curr_item.golden_data, curr_item.duv_data),
            UVM_MEDIUM)
        // coverage on b
      end

    end

    // At each clock cycle, update elapsed_clocks for each STORE queue item
    foreach (store_queue[i]) begin
      store_queue[i].elapsed_clocks++;
    end

    // Reset flag
    has_item = 0;

    // Increment total number of processed packets
    processed_packets++;

    // Update corresponding UVM DB
    uvm_config_db#(int)::set(null, "*", "processed_packets", processed_packets);

  endfunction : write


  /**
   * REPORT PHASE:
   *  Update error count after simulation cycle, and, if fault-simulating,
   *  save the current fault and injected value to file
   */
  virtual function void report_phase(uvm_phase phase);
    super.report_phase(phase);

    if (error > 0) begin
      // coverage off b

      `uvm_info("RED", $sformatf("Found %d errors", error), UVM_MEDIUM);

`ifdef FAULT_INJECTION_CAMPAIGN
      // Stop fault simulation on error throwing UVM_ERROR
      save_current_fault_to_file(injected_fault, injected_value, 1);
      `uvm_fatal("SCOREBOARD", "[SCOREBOARD] ========== FAULT SIMULATION ENDED ==========")
`endif  // FAULT_INJECTION_CAMPAIGN

      // coverage on b
    end else begin

`ifdef FAULT_INJECTION_CAMPAIGN
      save_current_fault_to_file(injected_fault, injected_value, 0);
`endif  // FAULT_INJECTION_CAMPAIGN

      `uvm_info("GREEN", "No error found", UVM_MEDIUM);

    end

    // Send error count to Test class for calculating correct STORE percentage
    uvm_config_db#(int)::set(null, "*", "num_errors", error);

  endfunction  // report_phase


endclass


`endif  // CLASS_DLX_SCOREBOARD_SVH
