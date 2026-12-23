module s(input clk, input rst, input rst_n, input [3:0] x, output reg [3:0] q); initial q = 4'd3; always @(posedge clk or posedge rst) if (!rst_n) q <= 4'd9; else q <= x; endmodule
module t(input clk, input rst_n, input [3:0] x, output [3:0] y); s u(clk, ~rst_n, rst_n, x, y); endmodule
