module t_w6(input clk, input [7:0] a, output [95:0] y, z); wire signed [95:0] b = 96'sh800000000000000000000000, c = -1; assign y = b / c; assign z = b % c; endmodule
