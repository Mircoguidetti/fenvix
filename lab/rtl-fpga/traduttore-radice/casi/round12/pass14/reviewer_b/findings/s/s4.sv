module t_s4(input a, e, output y, z); assign (weak0, weak1) y = 1'b1; assign y = e ? a : 1'bz; tran(z, y); endmodule
