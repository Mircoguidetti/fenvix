module l_clk(input clk, input [3:0] d, output logic [3:0] q, r); always_latch if (clk) q = d; always_ff @(posedge clk) r <= q; endmodule
