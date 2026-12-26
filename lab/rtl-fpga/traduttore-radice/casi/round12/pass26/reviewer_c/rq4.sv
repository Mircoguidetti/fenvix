module rq4(input clk, input [7:0] a, output logic [7:0] q, r); logic l; always_latch if (!clk) l = a[0]; always @(posedge clk iff l) q <= a; wire g = clk & l; always @(posedge g) r <= a; endmodule
