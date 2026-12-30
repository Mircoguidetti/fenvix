// signs and widths across ports and operators
module e02_s (input signed [11:0] a, input [11:0] b, output signed [5:0] c, output [9:0] d); assign c = a >>> 3; assign d = b + a; endmodule
module e02 (input clk, input signed [3:0] x, input [3:0] y, input signed [7:0] z, output signed [11:0] p, output [11:0] q, r, s, output [9:0] t, output [15:0] u, v, w, output g0, g1, g2, output reg signed [15:0] acc);
  e02_s u0 (.a(x), .b(x), .c(p), .d(q)), u1 (.a(y), .b({x, y}), .c(r), .d(s[9:0])), u2 (.a(x * z), .b(-y), .c(), .d(t));
  assign s[11:10] = {x} >>> 1; assign u = x * z + y, v = $signed(y) * z, w = (x < 0) ? x : z >>> 1;
  assign g0 = x < y, g1 = $signed({1'b0, y}) > z, g2 = x[3:0] == -4'sd8;
  always @(posedge clk) acc <= acc + (x * $signed({1'b0, y})) - ((z >>> 2) & 8'shF0);
endmodule
