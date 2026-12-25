module t(input clk, input ld, input [3:0] a, output reg [3:0] q); always @(posedge clk or posedge ld) if (ld) q <= a; else q <= q + 1; endmodule
