module k_edge_kw(input clk, input [7:0] d, output logic [7:0] q, output logic [7:0] r); always @(edge clk) q <= q + d; always @(clk) r <= q ^ d; endmodule
