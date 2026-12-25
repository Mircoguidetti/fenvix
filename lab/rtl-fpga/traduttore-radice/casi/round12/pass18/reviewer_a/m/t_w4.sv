module t_w4(input clk, input [7:0] a, output [31:0] y, z, w); wire signed [31:0] b = -7, c = 2; assign y = b / c; assign z = b % c; assign w = b >>> c; endmodule
