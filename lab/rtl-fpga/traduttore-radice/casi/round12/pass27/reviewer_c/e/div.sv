module top(input signed [64:0] a, b, output signed [64:0] q, r, output [64:0] u); assign q = a / b; assign r = a % b; assign u = $unsigned(a) / $unsigned(b); endmodule
