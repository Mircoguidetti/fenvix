module t(input [3:0] a, output q, r);
localparam [3:0] K = 4'b1xx0;
assign q = a ==? K; assign r = a === K;
endmodule
