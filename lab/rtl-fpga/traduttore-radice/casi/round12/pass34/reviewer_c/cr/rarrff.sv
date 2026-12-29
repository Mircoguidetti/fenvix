module t(input clk, input [6:0] d, output [6:0] q);
real v [0:1]; always @(posedge clk) v[0] = 1.5; assign q = d;
endmodule
