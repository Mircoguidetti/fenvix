module a4(input clk, input ld, input [2:0] n, input [99:0] d, input [2:0] a, output reg [99:0] y [0:7]);
  integer i;
  always @(posedge clk) for (i = 0; i < n; i = i + 1) y[(i + a) % 8][i*3 +: 40] <= y[i][d[2:0] +: 40] ^ d;
endmodule
