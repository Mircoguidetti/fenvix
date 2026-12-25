module nh(input clk, c, input [7:0] a, b, output [7:0] o); tri1 [7:0] w; assign w = c ? a : 8'bz; assign o = w; endmodule
