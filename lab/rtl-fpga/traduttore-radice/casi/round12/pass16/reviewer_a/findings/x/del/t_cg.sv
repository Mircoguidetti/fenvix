module t_cg(input clk, input a, b, output y); tri1 w; assign w = b ? a : 1'bz; assign y = w; endmodule
