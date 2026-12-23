module t(input clk, input rst_n, input [3:0] x, output [3:0] y); wire nr = ~rst_n; reg [3:0] q = 4'd3; always @(posedge clk or posedge nr) if (!rst_n) q <= 4'd9; else q <= x; assign y = q; endmodule
