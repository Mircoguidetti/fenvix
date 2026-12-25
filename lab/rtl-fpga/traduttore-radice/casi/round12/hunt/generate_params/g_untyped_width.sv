module uw #(parameter P = 1)(input [7:0] a, output [15:0] y, output [7:0] b, output s); assign y = a + P; assign b = $bits(P); assign s = P < 0; endmodule
module g_untyped_width(input clk, input [7:0] a, output [15:0] y0, y1, y2, y3, output [7:0] b0, b1, b2, b3, output [3:0] s);
  uw #(-1) u0(a, y0, b0, s[0]); uw #(4'hf) u1(a, y1, b1, s[1]); uw #(-4'sd1) u2(a, y2, b2, s[2]); uw #('1) u3(a, y3, b3, s[3]);
endmodule
