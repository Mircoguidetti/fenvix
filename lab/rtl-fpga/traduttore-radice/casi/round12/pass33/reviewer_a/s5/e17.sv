module t(input clk, input ld, input [3:0] d, output logic [3:0] q); always @(posedge clk or posedge ld) if (ld) q <= d; else q <= q + 1; endmodule
