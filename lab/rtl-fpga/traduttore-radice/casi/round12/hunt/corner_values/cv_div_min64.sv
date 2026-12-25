module cv_div_min64(input clk, input signed [63:0] a, b, output logic signed [63:0] q, r); assign q = a / b; assign r = a % b; endmodule
