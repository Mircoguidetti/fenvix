module m6(input clk, input we, input [9:0] r, input [5:0] c, input [7:0] d, output logic [7:0] q);
  // 1024 x 64 bytes cleared with two loops, plus the valid bits
  logic [7:0] m [1024][64]; logic v [1024][64]; integer i, j;
  initial for (i = 0; i < 1024; i = i + 1) for (j = 0; j < 64; j = j + 1) begin m[i][j] = 0; v[i][j] = 0; end
  always @(posedge clk) begin if (we) begin m[r][c] <= d; v[r][c] <= 1; end q <= v[r][c] ? m[r][c] : 8'hff; end
endmodule
