module c #(parameter P = 1)(input [7:0] a, output [15:0] y); assign y = a + P; endmodule
module n05_param_untyped_two_sign(input clk, input [7:0] a, output reg [15:0] q); wire [15:0] x, y; c #(4'sb1010) u(a, x); c #(4'b1010) v(a, y); always @(posedge clk) q <= x ^ (y << 1); endmodule
