module t_s4b(input a, e, output y); assign (weak0, weak1) y = 1'b1; assign y = e ? a : 1'bz; endmodule
