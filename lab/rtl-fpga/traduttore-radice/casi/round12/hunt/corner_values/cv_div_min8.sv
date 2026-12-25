module cv_div_min8(input clk, input signed [7:0] a, b, output logic signed [7:0] q, r, output logic signed [8:0] w); assign q = a / b; assign r = a % b; assign w = a / b; endmodule
