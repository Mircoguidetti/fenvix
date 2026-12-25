module cv_div_min32(input clk, input signed [31:0] a, b, output logic signed [31:0] q, r); assign q = a / b; assign r = a % b; endmodule
