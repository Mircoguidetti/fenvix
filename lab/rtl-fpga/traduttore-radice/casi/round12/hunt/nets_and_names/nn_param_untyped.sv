module pu #(parameter P = 1)(input [7:0] a, output [31:0] y, output [7:0] b); assign y = $bits(P); assign b = {a[3:0], a[7:4]} ^ P; endmodule
module nn_param_untyped(input clk, input [7:0] a, output [31:0] q, r, s, output [23:0] b); pu u(a, q, b[7:0]); pu #(1'b1) v(a, r, b[15:8]); pu #(12'sd1) w(a, s, b[23:16]); endmodule
