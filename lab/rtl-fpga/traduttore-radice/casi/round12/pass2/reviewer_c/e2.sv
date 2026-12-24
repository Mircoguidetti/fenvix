module e2(input clk, input rst, input [3:0] a, input [2:0] c, output reg [3:0] q);
  reg [3:0] m [0:3];
  always @(posedge clk) m[c[1:0]][4] <= a[0];
  always @(posedge clk) q <= m[c[1:0]];
endmodule
