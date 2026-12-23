module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] q; always @(posedge clk) if (a) q <= 4'b1z0z; else q <= x; assign y = q; endmodule
