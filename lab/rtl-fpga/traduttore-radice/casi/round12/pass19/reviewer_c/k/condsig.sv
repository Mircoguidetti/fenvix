module t(input signed [3:0] a, input [7:0] b, input c, output [15:0] q, r);
assign q = c ? a : b; assign r = {8'd0, b} * (c ? a : 4'sd2);
endmodule
