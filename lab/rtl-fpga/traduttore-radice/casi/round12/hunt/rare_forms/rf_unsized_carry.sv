module rf_unsized_carry(input clk, input [15:0] a, b, output [15:0] q, r, s); assign q = (a + b) >> 1; assign r = (a + b + 0) >> 1; assign s = 16'(a + b) >> 1; endmodule
