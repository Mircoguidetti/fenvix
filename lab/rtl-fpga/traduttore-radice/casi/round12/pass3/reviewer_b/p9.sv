module p9(input clk, input [127:0] d, output reg [127:0] r);
  // bit reversal by bytes with an index computed at run time, 16 rounds: Verilator unrolls it
  integer i;
  always @(posedge clk) for (i = 0; i < 128; i = i + 1) r[i ^ d[6:0]] <= r[i] ^ d[i];
endmodule
