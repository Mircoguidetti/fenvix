module t(input clk, r1, r2, input [3:0] d, output reg [3:0] q); wire rn = ~(r1 | r2); always @(posedge clk or negedge rn) if (!rn) q <= 1; else q <= q * d; endmodule
