module t(input clk, input rst_n, input [3:0] x, output [3:0] y); wire nr = ~rst_n; reg [3:0] q = 4'd3; always @(posedge clk or posedge nr) if (nr) q <= 4'd9; else q <= 4'd5; assign y = q; endmodule
