module t(input clk, input en, input [3:0] a, output reg [3:0] q); reg l; always_latch if (!clk) l = en; wire g = clk & l; always_ff @(posedge g) q <= q + a; endmodule
