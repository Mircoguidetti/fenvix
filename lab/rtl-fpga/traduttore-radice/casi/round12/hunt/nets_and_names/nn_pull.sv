module nn_pull(input clk, input a, e, output q, r); wire w, v; pullup (w); pulldown (v); assign w = e ? a : 1'bz; assign v = e ? a : 1'bz; assign q = w; assign r = v; endmodule
