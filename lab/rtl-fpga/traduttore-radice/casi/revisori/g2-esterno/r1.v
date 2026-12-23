module t(input clk, input a, input [3:0] x, output [3:0] y, z); reg [3:0] k; reg [3:0] q; wire [3:0] u; always @(posedge clk) q <= k ^ x; assign y = q; assign z = u ^ q; endmodule
