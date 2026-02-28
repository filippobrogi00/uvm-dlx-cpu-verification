interface iface_adder (
    input logic [7:0] a,
    input logic [7:0] b,
    input logic [8:0] sum
);
endinterface

// Merged probe interface for both internal signals
interface iface_probe_internals (
    input logic sig_one,
    input logic sig_zero
);
endinterface

// Probe interface for FINISHED_DRIVING control signal
interface iface_probe_finished (
    input logic finished
);
endinterface
