module t(input clk, input [3:0] d, output [3:0] y); reg [3:0] q; integer k; initial begin q = 0; for (k=0;k<4;k=k+1) q[k] = k[0]; end
 always @(posedge clk) if (d[0]) q <= d; assign y = q; endmodule
