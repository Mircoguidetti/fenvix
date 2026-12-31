// signedness traps
module t(input clk, input signed [7:0] a, b, input [7:0] u, input [3:0] sh, output signed [15:0] o0, o1, o2, output [15:0] o3, o4, output c0, c1, c2, c3, output reg signed [15:0] o5, output [31:0] o6, output signed [8:0] o7);
  assign o0 = a * b, o1 = a * u, o2 = (a * b) >>> sh, o3 = {a} * b, o4 = a[7:0] + b; assign c0 = a < b, c1 = a < u, c2 = $signed(u) < b, c3 = (a + b) > 8'sd100;
  always @(posedge clk) case (1'b1) a > 0: o5 <= a >>> 1; a < -8'sd64: o5 <= (u > 3) ? a : u; default: o5 <= -a; endcase
  assign o6 = {{24{a[7]}}, a} >>> sh, o7 = c0 ? a : 9'sh1ff + b;
endmodule
