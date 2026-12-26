module h6(input clk, input [7:0] d, output logic [7:0] q); logic l; always_latch if (clk) l = d[0]; always_ff @(posedge clk iff l) q <= d; endmodule
