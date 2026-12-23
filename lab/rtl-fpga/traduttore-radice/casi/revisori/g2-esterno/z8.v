module t(input clk, input a, input [3:0] x, output [3:0] y); reg [3:0] q; wire [3:0] w; assign w = a ? x : 4'bz; assign w = a ? 4'bz : ~x; always @(posedge clk) q <= w; assign y = q; endmodule
