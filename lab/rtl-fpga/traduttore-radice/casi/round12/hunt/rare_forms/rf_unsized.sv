module rf_unsized(input clk, input [39:0] a, output [39:0] q, r, s, output t); assign q = a + 'h1_0000_0000; assign r = '1; assign s = a & ~1; assign t = a == '1; endmodule
