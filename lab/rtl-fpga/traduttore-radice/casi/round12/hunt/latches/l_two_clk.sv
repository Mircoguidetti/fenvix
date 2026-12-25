module l_two_clk(input clk, clk2, input [3:0] d, output logic [3:0] q, r); always_latch if (clk2) q = d; always_ff @(posedge clk) r <= q + r; endmodule
