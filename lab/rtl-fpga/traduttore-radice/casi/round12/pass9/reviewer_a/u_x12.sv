module t(input clk, input signed [3:0] s, input [3:0] p, input signed [31:0] a,b, output [15:0] y, output signed [31:0] q, r); assign y = (s**p); assign q = a/b; assign r = a % b; endmodule
