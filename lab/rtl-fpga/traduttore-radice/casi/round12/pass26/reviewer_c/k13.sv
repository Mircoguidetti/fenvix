module k13(input clk, en, f, input [7:0] a, output logic [7:0] q, r);
logic [7:0] m[8]; logic l; always_latch if (en) l = f;
always_comb q = m[a[2:0]];
always @(posedge clk) if (f) m[a[5:3]] <= a; always @(posedge clk iff !en) r <= m[a[7:5]];
endmodule
