module s(input clk, output reg [3:0] q); initial q = 4'd3; always @(posedge clk) q <= q + 1; endmodule
module m(input clk, output [3:0] q); s u(clk, q); endmodule
module t(input clk, output reg [3:0] z); wire [3:0] y; m u(clk, y); always @(posedge clk) z <= y; endmodule
