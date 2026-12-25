module fa5(input clk, input [3:0] a, b, input oe, output [3:0] y, output [3:0] z);
 tri [3:0] t; assign t = oe ? a : 4'bz; assign t = !oe ? b : 4'bz; assign y = t; wire (pull1, strong0) x = 1; tri0 d; assign d = oe ? a[0] : 1'bz; assign z = {x, d, a[1:0]};
endmodule
