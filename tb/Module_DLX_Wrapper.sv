// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

// Wrapper for plug-and-play DUV instantiation
module Module_DLX_Wrapper #(
    parameter int IR_SIZE = 32,  // Instruction size.
    parameter int PC_SIZE = 32
) (
    Iface_DLX.DUV dlx_iface  // pass modport DUV as argument
);

  // Instantiate DUV and connect port signals to input interface.
  DLX
  `ifndef POSTSYN_SIMULATION
    `ifndef FAULT_INJECTION_CAMPAIGN
      #(
          .IR_SIZE   (IR_SIZE),
          .PC_SIZE   (PC_SIZE)
        )
    `endif // FAULT_INJECTION_CAMPAIGN
  `endif // POSTSYN_SIMULATION
   DLX_inst ( // WARN: PARSER COMMENT, DO NOT CHANGE/REMOVE
      // Inputs
      .Clk                  (dlx_iface.Clk),
      .nRst                 (dlx_iface.nRst)
  );

  // Use a Probe interface to access internal PC and IR DUV signals.
  bind DLX_inst Iface_Probe_PCIR bind_inst_PCIR (PC, IR);

  // Use another Probe interface to access IRAM contents (to be filled with random program)
  bind DLX_inst.IRAM_I Iface_Probe_IRAM bind_inst_IRAM (IRAM_mem, FIRMWARE_LOADED);

  // Use a third interface to access DRAM signals
  bind DLX_inst.DRAM_I Iface_Probe_DRAM bind_inst_DRAM (DRAM_mem);

endmodule

