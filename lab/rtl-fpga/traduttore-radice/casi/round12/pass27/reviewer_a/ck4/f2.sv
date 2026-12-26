module f2(input clk, c2, input [7:0] d, output logic [7:0] q, r); always_latch if (clk) q = d; always_latch if (c2) r = q; endmodule
