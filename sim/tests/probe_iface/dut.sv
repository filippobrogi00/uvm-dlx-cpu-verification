module dut_adder (
    input  logic [7:0] a,
    input  logic [7:0] b,
    output logic [8:0] sum
);

  // Bogus internal signals
  logic internal_always_one;
  logic internal_always_zero;

  // Control signal
  logic FINISHED_DRIVING;

  // Drive internal signals procedurally
  initial begin
    internal_always_one  = 1'b1;
    internal_always_zero = 1'b0;
    #5;
    FINISHED_DRIVING = 1'b1;
  end

  assign sum = a + b;

endmodule
