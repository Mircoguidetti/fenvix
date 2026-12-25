module in4(input clk, input [7:0] d, output reg [3:0] q, output kk);
 reg k; initial k = 1; always @(posedge k) q <= 5; assign kk = k; always @(posedge clk) k <= d[0];
endmodule
