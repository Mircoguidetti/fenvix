module t_k2(input a, e, output y); wire v; assign (weak0, weak1) v = 1'b1; assign v = e ? 1'b0 : 1'bz; assign y = v; endmodule
