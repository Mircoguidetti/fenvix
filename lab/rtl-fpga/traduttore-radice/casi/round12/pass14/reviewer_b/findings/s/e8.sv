module t_e8(input a, b, output y, z); wire w; assign w = a; assign w = b; assign y = w; trireg t; assign t = a ? b : 1'bz; assign z = t; endmodule
