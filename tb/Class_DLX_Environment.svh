// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

`ifndef CLASS_DLX_ENVIRONMENT_SVH
`define CLASS_DLX_ENVIRONMENT_SVH

/*
* ENVIRONMENT:
  * Contains multiple reusable verification components
  * Defines their default configuration as required by the application
  * A "System-level Environment" may also contain sub-"Block-level
  * Environments"
* */

class Class_DLX_Environment extends uvm_env;
  // Register to Factory
  // coverage off bcs
  `uvm_component_utils(Class_DLX_Environment)
  // coverage on bcs

  // Constructor
  function new(string name = "Class_DLX_Environment", uvm_component parent = null);
    super.new(name, parent);
  endfunction

  // Agent
  Class_DLX_Agent dlx_agent;
  // Scoreboard
  Class_DLX_Scoreboard dlx_scoreboard;
  // Coverage Tracker
  Class_DLX_CoverageTracker dlx_coverage_tracker;

  /*
  * BUILD PHASE: Build components
  * */
  virtual function void build_phase(uvm_phase phase);
    super.build_phase(phase);

    // Create components
    dlx_agent = Class_DLX_Agent::type_id::create("dlx_agent", this);
    dlx_scoreboard = Class_DLX_Scoreboard::type_id::create("dlx_scoreboard", this);
    dlx_coverage_tracker = Class_DLX_CoverageTracker::type_id::create("dlx_coverage_tracker", this);
  endfunction : build_phase

  /*
  * CONNECT PHASE:
    * Connect Analysis Ports from Agent to Scoreboard.
    * Connect Functional Coverage component Analysis Ports.
  * */
  virtual function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    /* Subscribers */
    // Connect Scoreboard's Implementation Port with Monitor's Port (Subscribe Scoreboard to Monitor)
    dlx_agent.dlx_monitor.analysis_port.connect(dlx_scoreboard.analysis_port_imp);
    // Connect CoverageTracker's Implementation port with Monitor's port (Subscribe CoverageTracker to Monitor)
    dlx_agent.dlx_monitor.analysis_port.connect(dlx_coverage_tracker.analysis_port_imp);

  endfunction : connect_phase


endclass




`endif  // CLASS_DLX_ENVIRONMENT_SVH
