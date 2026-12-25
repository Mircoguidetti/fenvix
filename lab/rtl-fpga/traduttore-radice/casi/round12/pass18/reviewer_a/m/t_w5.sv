module t_w5(input clk, input [7:0] a, output [31:0] y, z, w, x); wire signed [7:0] b = 2, c = -1, d = -1, e = 3; assign y = b ** c; assign z = d ** c; assign w = d ** e; assign x = c ** a; endmodule
