module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] q = 4'bz0z0; always @(posedge clk) if (a) q <= x; assign y = q; endmodule
