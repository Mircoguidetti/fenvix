module m2(input clk, input a, b, input [3:0] d, output logic [3:0] q, w, z, output logic o); // clock muxes, data as clock, both edges
 wire ck = a ? clk : ~clk; always_ff @(posedge ck) q <= d; always_ff @(posedge b) w <= q; logic en; always_ff @(negedge clk) en <= a; wire g2 = clk & en; always_ff @(posedge g2, posedge b) if (b) z<=0; else z<=z+1; always_ff @(posedge clk iff a) o <= ~o; endmodule
