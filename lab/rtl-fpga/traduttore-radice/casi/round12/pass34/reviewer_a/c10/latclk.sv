module t(input clk, en, input [3:0] d, output logic [3:0] q, output logic l); always_latch if (~clk) l <= en; always_ff @(negedge clk iff l) q <= q + d; endmodule
