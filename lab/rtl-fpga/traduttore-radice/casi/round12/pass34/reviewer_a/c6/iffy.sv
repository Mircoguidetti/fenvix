module t(input clk, en, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk iff en) q <= d; endmodule
