`timescale 1ns / 1ns

import uvm_pkg::*;
`include "uvm_macros.svh"

module tbtop;

  parameter int RAM_DEPTH = 8;
  parameter int I_SIZE = 32;

  logic              nRst;
  logic [I_SIZE-1:0] Addr;
  logic [I_SIZE-1:0] Dout;

  // ---- Instantiate the VHDL IRAM DUT ----
  IRAM #(
      .RAM_DEPTH(RAM_DEPTH),
      .I_SIZE   (I_SIZE)
  ) iram_inst (
      .nRst(nRst),
      .Addr(Addr),
      .Dout(Dout)
  );

  // ---- Bind probe interfaces into the DUT ----
  bind iram_inst iface_probe_iram_mem #(
      .RAM_DEPTH(RAM_DEPTH),
      .I_SIZE   (I_SIZE)
  ) bind_probe_mem (
      .iram_mem       (IRAM_mem),
      .firmware_loaded(FIRMWARE_LOADED)
  );

  bind iram_inst iface_probe_iram_ready bind_probe_ready (.iram_ready(IRAM_READY));
  bind iram_inst iface_probe_iram_dout #(.I_SIZE(I_SIZE)) bind_probe_dout (.dout(Dout));

  // ---- Helper tasks using uvm_hdl_force / uvm_hdl_release ----
  // No generate blocks needed — string paths are built at runtime.

  task force_iram_row(input int idx, input logic [I_SIZE-1:0] val);
    string path;
    path = $sformatf("tbtop.iram_inst.IRAM_mem[%0d]", idx);
    if (!uvm_hdl_force(path, val)) $display("ERROR: uvm_hdl_force failed for %s", path);
  endtask

  task release_iram_row(input int idx);
    string path;
    path = $sformatf("tbtop.iram_inst.IRAM_mem[%0d]", idx);
    if (!uvm_hdl_release(path)) $display("ERROR: uvm_hdl_release failed for %s", path);
  endtask

  task force_all_iram(input logic [I_SIZE-1:0] val);
    for (int i = 0; i < RAM_DEPTH; i++) begin
      force_iram_row(i, val);
    end
  endtask

  task release_all_iram();
    for (int i = 0; i < RAM_DEPTH; i++) begin
      release_iram_row(i);
    end
  endtask

  // ---- Stimulus ----
  initial begin
    $display("=== IRAM Probe Interface Test (uvm_hdl_force) ===");

    // Step 1: Assert reset to trigger firmware loading
    nRst = 1'b0;
    Addr = '0;

    // Step 2: Wait for FIRMWARE_LOADED to become 1
    $display("[%0t] Waiting for FIRMWARE_LOADED...", $time);
    wait (iram_inst.bind_probe_mem.firmware_loaded === 1'b1);
    #1;
    $display("[%0t] FIRMWARE_LOADED = %b", $time, iram_inst.bind_probe_mem.firmware_loaded);

    // Step 3: Release reset
    nRst = 1'b1;
    #1;

    // Step 4: Print IRAM contents BEFORE overwrite
    $display("");
    $display("---- IRAM Contents BEFORE overwrite ----");
    for (int i = 0; i < RAM_DEPTH; i++) begin
      $display("[%0t] IRAM_mem[%0d] = 0x%08h", $time, i, iram_inst.bind_probe_mem.iram_mem[i]);
    end

    // Step 5: Overwrite every row to 0xFFFFFFFF
    $display("");
    $display("---- Overwriting IRAM with 0xFFFFFFFF ----");
    force_all_iram(32'hFFFF_FFFF);
    #1;

    // Step 6: Read back AFTER overwrite
    $display("");
    $display("---- IRAM Contents AFTER overwrite ----");
    for (int i = 0; i < RAM_DEPTH; i++) begin
      $display("[%0t] IRAM_mem[%0d] = 0x%08h", $time, i, iram_inst.bind_probe_mem.iram_mem[i]);
    end

    // Step 7: Verify all entries are 0xFFFFFFFF
    $display("");
    $display("---- Verification (while forced) ----");
    begin
      bit all_ff = 1;
      for (int i = 0; i < RAM_DEPTH; i++) begin
        if (iram_inst.bind_probe_mem.iram_mem[i] !== 32'hFFFF_FFFF) begin
          $display("FAILED: IRAM_mem[%0d] = 0x%08h (expected 0xFFFFFFFF)", i,
                   iram_inst.bind_probe_mem.iram_mem[i]);
          all_ff = 0;
        end
      end
      if (all_ff) $display("SUCCESS: All %0d IRAM entries overwritten to 0xFFFFFFFF!", RAM_DEPTH);
      else $display("FAILED: Some IRAM entries were NOT overwritten correctly");
    end

    // Step 8: Release all forces
    $display("");
    $display("---- Releasing forces ----");
    release_all_iram();
    #1;

    // Step 9: Read back AFTER release (should revert to original firmware)
    $display("");
    $display("---- IRAM Contents AFTER release ----");
    for (int i = 0; i < RAM_DEPTH; i++) begin
      $display("[%0t] IRAM_mem[%0d] = 0x%08h", $time, i, iram_inst.bind_probe_mem.iram_mem[i]);
    end

    $display("");
    $display("=== Test Complete ===");
    $finish;
  end

endmodule
