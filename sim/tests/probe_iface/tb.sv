// module toptb;

//   logic [7:0] a, b;
//   logic [8:0] sum;

//   // Instantiate DUT
//   dut_adder dut_inst (
//       .a  (a),
//       .b  (b),
//       .sum(sum)
//   );

//   // --- Bind probe interfaces into the DUT instance ---
//   bind dut_inst iface_adder bind_ports (
//       .a  (a),
//       .b  (b),
//       .sum(sum)
//   );

//   bind dut_inst iface_probe_one bind_probe_one (.sig_one(internal_always_one));
//   bind dut_inst iface_probe_zero bind_probe_zero (.sig_zero(internal_always_zero));

//   // --- Testbench logic ---
//   initial begin
//     a = 8'd10;
//     b = 8'd20;
//     #1;

//     // --- Print original values ---
//     $display("=== BEFORE assignment ===");
//     $display("[%0t] Probe ONE  -> internal_always_one  = %b", $time,
//              dut_inst.bind_probe_one.sig_one);
//     $display("[%0t] Probe ZERO -> internal_always_zero = %b", $time,
//              dut_inst.bind_probe_zero.sig_zero);
//     $display("[%0t] DUT ports  -> a=%0d, b=%0d, sum=%0d", $time, dut_inst.bind_ports.a,
//              dut_inst.bind_ports.b, dut_inst.bind_ports.sum);

//     // --- Try direct assignment through hierarchical path ---
//     $display("\n=== Attempting direct assignment (=) ===");
//     dut_inst.internal_always_one  = 1'b0;  // try to flip 1 -> 0
//     dut_inst.internal_always_zero = 1'b1;  // try to flip 0 -> 1
//     #1;

//     $display("[%0t] Probe ONE  -> internal_always_one  = %b (expected 0)", $time,
//              dut_inst.bind_probe_one.sig_one);
//     $display("[%0t] Probe ZERO -> internal_always_zero = %b (expected 1)", $time,
//              dut_inst.bind_probe_zero.sig_zero);

//     // Check if direct assignment worked
//     if (dut_inst.bind_probe_one.sig_one === 1'b0 && dut_inst.bind_probe_zero.sig_zero === 1'b1)
//       $display("SUCCESS: Direct assignment (=) worked!");
//     else $display("FAILED: Direct assignment (=) did NOT stick (continuous assign overrode it)");

//     $display("\n=== Test complete ===");
//     $finish;
//   end

// endmodule

module toptb;

  logic [7:0] a, b;
  logic [8:0] sum;

  // Instantiate DUT
  dut_adder dut_inst (
      .a  (a),
      .b  (b),
      .sum(sum)
  );

  // --- Bind probe interfaces into the DUT instance ---
  bind dut_inst iface_adder bind_ports (
      .a  (a),
      .b  (b),
      .sum(sum)
  );

  bind dut_inst iface_probe_internals bind_probe_internals (
      .sig_one (internal_always_one),
      .sig_zero(internal_always_zero)
  );

  bind dut_inst iface_probe_finished bind_probe_finished (.finished(FINISHED_DRIVING));

  // --- Testbench logic ---
  initial begin
    a = 8'd10;
    b = 8'd20;

    // --- Wait for DUT to finish driving its internal signals ---
    $display("[%0t] Waiting for FINISHED_DRIVING...", $time);
    wait (dut_inst.bind_probe_finished.finished === 1'b1);
    #1;

    // --- Print original values ---
    $display("\n=== AFTER DUT finished driving ===");
    $display("[%0t] Probe internals -> sig_one  = %b", $time,
             dut_inst.bind_probe_internals.sig_one);
    $display("[%0t] Probe internals -> sig_zero = %b", $time,
             dut_inst.bind_probe_internals.sig_zero);
    $display("[%0t] DUT ports       -> a=%0d, b=%0d, sum=%0d", $time, dut_inst.bind_ports.a,
             dut_inst.bind_ports.b, dut_inst.bind_ports.sum);

    // --- Direct assignment: override procedural drivers ---
    $display("\n=== Applying direct assignment (=) ===");
    dut_inst.internal_always_one  = 1'b0;  // flip 1 -> 0
    dut_inst.internal_always_zero = 1'b1;  // flip 0 -> 1
    #1;

    $display("[%0t] Probe internals -> sig_one  = %b (expected 0)", $time,
             dut_inst.bind_probe_internals.sig_one);
    $display("[%0t] Probe internals -> sig_zero = %b (expected 1)", $time,
             dut_inst.bind_probe_internals.sig_zero);

    if (dut_inst.bind_probe_internals.sig_one === 1'b0 &&
        dut_inst.bind_probe_internals.sig_zero === 1'b1)
      $display("SUCCESS: direct assignment worked!");
    else $display("FAILED: direct assignment did NOT work");

    // --- Restore original values ---
    $display("\n=== Restoring original values ===");
    dut_inst.internal_always_one  = 1'b1;
    dut_inst.internal_always_zero = 1'b0;
    #1;

    $display("[%0t] Probe internals -> sig_one  = %b (expected 1)", $time,
             dut_inst.bind_probe_internals.sig_one);
    $display("[%0t] Probe internals -> sig_zero = %b (expected 0)", $time,
             dut_inst.bind_probe_internals.sig_zero);

    if (dut_inst.bind_probe_internals.sig_one === 1'b1 &&
        dut_inst.bind_probe_internals.sig_zero === 1'b0)
      $display("SUCCESS: restored original values!");
    else $display("FAILED: could NOT restore original values");

    $display("\n=== Test complete ===");
    $finish;
  end

endmodule
