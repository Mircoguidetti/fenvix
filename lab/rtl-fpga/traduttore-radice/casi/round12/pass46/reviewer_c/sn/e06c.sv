module e06c(input clk, en, input [7:0] d, output logic [7:0] q, output logic [7:0] l); // pulse latch and flop from the same enable
logic e; always_latch if (!clk) e = en; wire g = clk & e; always_latch if (g) l = d; always_ff @(posedge g) q <= l ^ d; endmodule
