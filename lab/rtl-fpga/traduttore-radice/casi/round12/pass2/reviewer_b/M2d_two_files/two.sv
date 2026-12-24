module two(input clk, input s, input [3:0] a, b,
           output reg [3:0] y, output [3:0] q);
  always @(a or b or s) y = s ? a : b;
  reg4 r(clk, y, q);
endmodule
