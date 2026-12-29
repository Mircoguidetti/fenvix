module t(input clk, ld, input [3:0] d, output reg [3:0] q); always @(posedge clk or posedge ld) if (ld) q <= d; else q <= q + 1; endmodule
