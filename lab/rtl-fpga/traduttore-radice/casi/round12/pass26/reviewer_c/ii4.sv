module ii4(input clk, en, f, input [7:0] a, output logic [7:0] q, output logic v); // two-phase latch design with a qualified clock
logic qual; always_latch if (en) qual = f; always_ff @(posedge clk iff qual) q <= a; always_ff @(posedge clk) v <= f; endmodule
