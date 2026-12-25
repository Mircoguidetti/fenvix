module rf_case_eq(input clk, input [3:0] a, b, output q, r, s, t); assign q = a === b; assign r = a !== 4'b1x01; assign s = a ==? 4'b1?0?; assign t = a !=? 4'b0??1; endmodule
