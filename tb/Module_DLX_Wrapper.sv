// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

// Wrapper for plug-and-play DUV instantiation
module Module_DLX_Wrapper #(
    parameter int IR_SIZE = 32,  // Instruction size.
    parameter int PC_SIZE = 32
) (
    Iface_DLX.DUV dlx_iface  // pass modport DUV as argument
);

  // Instantiate DUV and connect port signals to input interface.
  
`ifdef FAULT_INJECTION_CAMPAIGN
  DLX_lockstep
`else
  DLX
`endif
  `ifndef POSTSYN_SIMULATION
    // `ifndef FAULT_INJECTION_CAMPAIGN
      #(
          .IR_SIZE   (IR_SIZE),
          .PC_SIZE   (PC_SIZE)
        )
    // `endif // FAULT_INJECTION_CAMPAIGN
  `endif // POSTSYN_SIMULATION
   DLX_inst ( // WARN: PARSER COMMENT, DO NOT CHANGE/REMOVE
      // Inputs
`ifdef FAULT_INJECTION_CAMPAIGN
      .MismatchFlag_out         (dlx_iface.mismatchFlag),
`endif
      .Clk                  (dlx_iface.Clk),
      .nRst                 (dlx_iface.nRst)
  );

endmodule

