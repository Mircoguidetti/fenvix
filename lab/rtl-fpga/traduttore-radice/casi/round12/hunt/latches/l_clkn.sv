module l_clkn(input clk, input en, input [3:0] d, output logic [3:0] q, r); always_latch if (!clk && en) q = d; always_ff @(posedge clk) r <= q + 1; endmodule
