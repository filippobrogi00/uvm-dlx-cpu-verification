interface iface_probe_iram_mem #(
    parameter int RAM_DEPTH = 48,
    parameter int I_SIZE    = 32
) (
    input logic [I_SIZE-1:0] iram_mem       [0:RAM_DEPTH-1],
    input logic              firmware_loaded
);
endinterface

interface iface_probe_iram_ready (
    input logic iram_ready
);
endinterface

interface iface_probe_iram_dout #(
    parameter int I_SIZE = 32
) (
    input logic [I_SIZE-1:0] dout
);
endinterface
