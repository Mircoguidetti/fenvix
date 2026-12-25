module t_k4(input a, e, output y); assign (pull0, pull1) y = 1'b1; assign y = e ? 1'b0 : 1'bz; endmodule
