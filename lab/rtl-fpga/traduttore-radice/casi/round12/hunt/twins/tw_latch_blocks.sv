module tw_latch_blocks(input clk, input en, f, input [7:0] d, output logic [7:0] p, q); wire g = en & f, h = en & f; always_latch if (g) p = d; always_latch if (h) q = d; endmodule
