module t(input clk, input [3:0] d, output logic [3:0] q, p); always @(edge clk) q <= d + q; always_ff @(posedge clk) p <= q; endmodule
