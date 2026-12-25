module t_ch(input clk, input a, b, output y); trireg w; assign w = b ? a : 1'bz; assign y = w; endmodule
