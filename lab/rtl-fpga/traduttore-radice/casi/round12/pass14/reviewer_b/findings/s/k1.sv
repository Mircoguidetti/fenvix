module t_k1(input a, e, output y); wire v; assign (weak0, weak1) v = 1'b1; assign v = e ? a : 1'bz; assign y = v; endmodule
