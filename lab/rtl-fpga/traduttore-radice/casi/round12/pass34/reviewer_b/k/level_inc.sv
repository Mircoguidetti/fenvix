module t(input clk, input [3:0] d, output reg [3:0] q, r); always @(clk) if (clk) q = d; always @(clk or d) if (clk) r = d; endmodule
