module t_w2(input a, e, output y); wire sda; assign (weak1, highz0) sda = 1'b1; assign sda = e ? 1'b0 : 1'bz; assign y = sda; endmodule
