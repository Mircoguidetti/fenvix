module rf_power_neg(input clk, input signed [3:0] b, input signed [2:0] e, output signed [15:0] r, t); assign r = 16'(b) ** e; assign t = -1 ** e; endmodule
