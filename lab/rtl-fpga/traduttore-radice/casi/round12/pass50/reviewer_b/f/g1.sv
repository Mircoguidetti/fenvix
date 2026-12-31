module sb(input signed [3:0] a, input [7:0] b, input signed [7:0] c, output signed [3:0] o, output [3:0] u, output signed [7:0] w); assign o = a, u = a, w = b ^ c; endmodule
module g1(input signed [3:0] x, input [3:0] y, input clk, output [7:0] p, q, output signed [9:0] r, output [7:0] s, t, output [11:0] z);
  sb s0(.a(y), .b(x), .c(x), .o(p), .u(q), .w(r)); wire signed [5:0] k; sb s1(.a(x[2:0]), .b({x, y} + 1'b1), .c(-x), .o(k), .u(s), .w(t)); assign z = k + y;
endmodule
