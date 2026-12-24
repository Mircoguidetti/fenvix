module two(input clk, input [3:0] a, b, output [3:0] y, output reg [3:0] z);
  sub s(.b(b), .z(y));
  always @(a) z = ~a;
endmodule
