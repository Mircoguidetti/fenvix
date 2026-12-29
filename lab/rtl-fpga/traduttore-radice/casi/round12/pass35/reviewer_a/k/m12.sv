module t(input clk, input [1:0] m, input [3:0] a, output reg [3:0] q); wire g0 = clk & m[0], g1 = clk & m[1]; always @(posedge g0 or posedge g1) if (g1) q <= a; else q <= q + 1; endmodule
