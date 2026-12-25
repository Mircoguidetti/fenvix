module ra_clock_latch_high(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] l; always_latch if (clk) l = a; always_ff @(posedge clk) q <= l; endmodule
