module tb;
  logic [1:0][3:0] dram_packed;
  logic [1:0]      dram_partially_unpacked        [3:0];
  logic [3:0]      dram_partially_unpacked_reverse[1:0];
  logic            dram_unpacked                  [1:0] [3:0];

  initial begin

    // dram_packed             = '{'{4'h0, 4'h1, 4'h2, 4'h3}, '{4'h4, 4'h5, 4'h6, 4'h7}};

    // dram_partially_unpacked = '{'{4'h0, 4'h1, 4'h2, 4'h3}, '{4'h4, 4'h5, 4'h6, 4'h7}};

    // dram_unpacked           = '{'{4'h0, 4'h1, 4'h2, 4'h3}, '{4'h4, 4'h5, 4'h6, 4'h7}};

    // 2x4
    foreach (dram_packed[i]) begin
      foreach (dram_packed[i][j]) $display("DRAM UNPACKED[%d][%d]: %0h", i, j, dram_packed[i][j]);
    end

    // 4x2
    foreach (dram_partially_unpacked[i]) begin
      foreach (dram_partially_unpacked[i][j])
      $display("DRAM PARTIALLY UNPACKED[%d][%d]: %0h", i, j, dram_partially_unpacked[i][j]);
    end


    // 2x4
    foreach (dram_partially_unpacked_reverse[i]) begin
      foreach (dram_partially_unpacked_reverse[i][j])
      $display(
          "DRAM PARTIALLY UNPACKED REVERSE[%d][%d]: %0h",
          i,
          j,
          dram_partially_unpacked_reverse[i][j]
      );
    end

    // 2x4 same as totally packed
    foreach (dram_unpacked[i]) begin
      foreach (dram_unpacked[i][j])
      $display("DRAM UNPACKED[%d][%d]: %0h", i, j, dram_unpacked[i][j]);
    end
  end
endmodule
