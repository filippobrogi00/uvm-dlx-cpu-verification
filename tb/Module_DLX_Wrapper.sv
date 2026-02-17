// Copyright (c) 2026 Filippo Brogi, Giuseppe Maganuco, Mateus Ferreira. All Rights Reserved.

// Wrapper for plug-and-play DUT instantiation
module Module_DLX_Wrapper #(
    parameter int IR_SIZE = 32,  // Instruction size.
    parameter int PC_SIZE = 32
) (
    Iface_DLX.DUT dlx_iface  // pass modport DUT as argument
);

  // Instantiate DUT (dlx_sv SV wrapper inside design.sv) and connect each of its pins
  // to an interface's signals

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
      .Clk              (dlx_iface.Clk),
      .nRst             (dlx_iface.nRst),
      .DLX_VERIF_MODE     (dlx_iface.DLX_VERIF_MODE),
      .DLX_DRAM_WE_in     (dlx_iface.DLX_DRAM_WE_in),
      .DLX_DRAM_RE_in      (dlx_iface.DLX_DRAM_RE_in),
      .DLX_DRAM_ADDR_in     (dlx_iface.DLX_DRAM_ADDR_in),
      .DLX_DRAM_DATAIN_in    (dlx_iface.DLX_DRAM_DATAIN_in),
      // Output
      .DLX_DRAM_Out   (dlx_iface.DLX_DRAM_Out)
  );

endmodule

