module i3(input clk, c2, input [7:0] d, output logic [7:0] q, r, s); parameter TM = 0; wire tck = TM ? c2 : clk; wire g = clk | TM; wire nog = clk & 1'b0; logic l; always_latch if (!clk) l = d[0]; wire gg = l & (clk & ~nog);
always_ff @(posedge gg) q <= d; always_ff @(posedge c2) r <= d; always_ff @(posedge g or posedge nog) if (nog) s <= 0; else s <= r; endmodule
