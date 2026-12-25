module t(input clk, input [3:0] c, input d, output logic [3:0] q); always @(posedge c) q <= q + 1; endmodule
