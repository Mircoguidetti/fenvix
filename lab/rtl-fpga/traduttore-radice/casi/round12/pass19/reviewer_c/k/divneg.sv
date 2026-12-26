module t(input signed [3:0] a, input [7:0] b, output [15:0] q, r);
assign q = b + a / 4'sd3; assign r = b + (a >>> 1) + -a;
endmodule
