// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.
`ifndef CLASS_DLX_AGENT_SVH
`define CLASS_DLX_AGENT_SVH

/*
* AGENT: Encapsulates Sequencer, Driver and Monitor into a single entity and
* connects them via TLM interfaces.
* */

class Class_DLX_Agent extends uvm_agent;

  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Agent)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_Agent", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Components instantiation

  /*
  * SEQUENCER:
    * Generates data transactions as Class Objects
    * Sends them to the Driver for "execution"
  * */
  // NOTE: Since Driver is parameterized on SequenceItem, this too!
  uvm_sequencer #(Class_DLX_BaseSeqItem) dlx_sequencer;
  Class_DLX_Driver                       dlx_driver;
  Class_DLX_Monitor                      dlx_monitor;

  /*
  * BUILD PHASE : Create Monitor, and if Agent is "active", also create Sequencer and Driver
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create Sequencer
    dlx_sequencer = uvm_sequencer#(Class_DLX_BaseSeqItem)::type_id::create("dlx_sequencer", this);

    // Create Driver
    dlx_driver    = Class_DLX_Driver::type_id::create("dlx_driver", this);

    // Create Monitor
    dlx_monitor   = Class_DLX_Monitor::type_id::create("dlx_monitor", this);

  endfunction : build_phase

  /*
  * CONNECT PHASE :
    * Connect Sequencer to Driver if agent is active.
  * */
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect Driver's Port to Sequencer's Export
    dlx_driver.seq_item_port.connect(dlx_sequencer.seq_item_export);

  endfunction : connect_phase
endclass


`endif  // CLASS_DLX_AGENT_SVH
