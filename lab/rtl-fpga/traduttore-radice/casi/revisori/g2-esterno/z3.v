module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] q; wire [3:0] w = 4'bz1z0; always @(posedge clk) q <= w ^ x; assign y = q; endmodule
