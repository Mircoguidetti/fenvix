module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] q; always @(posedge clk) q <= a ? 4'bz : x; assign y = q; endmodule
