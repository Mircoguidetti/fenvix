module t(input clk, ld, input [3:0] d, k, output logic [3:0] q); always @(posedge clk or posedge ld) if (ld) q <= d; else q <= q + k; endmodule
