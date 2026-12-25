module t_w5(input a, e, f, output y); wire w; assign w = e ? a : 1'bz; assign w = f ? ~a : 1'bz; pulldown(w); assign y = w; endmodule
