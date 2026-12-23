module s(input c, input [3:0] x, output reg [3:0] q); always @(negedge c) q <= x + 1; endmodule
module t(input clk, input [3:0] x, output [3:0] y, z); s u(~clk, x, y); s v(clk, y, z); endmodule
