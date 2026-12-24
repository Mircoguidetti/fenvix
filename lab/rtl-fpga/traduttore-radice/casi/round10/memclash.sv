module Sm(input clk, input [2:0] a, input [7:0] d, output [7:0] q);
 reg [7:0] m [0:7]; always @(posedge clk) m[a] <= d; assign q = m[a+1];
endmodule
module memclash(input clk, input [2:0] a, input [7:0] d, output [7:0] q, output [7:0] q2);
 Sm u(clk, a, d, q); reg [7:0] \u.m [0:7]; always @(posedge clk) \u.m [a] <= ~d; assign q2 = \u.m [a+1];
endmodule
