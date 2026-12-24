module p2(input clk, input [79:0] x, input [6:0] s, output reg [79:0] y);
  integer i;
  always @(posedge clk) for (i = 0; i < 80; i = i + 1) y[(i + s) % 80] <= x[i] ^ y[i];
endmodule
