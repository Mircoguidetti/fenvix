module k2(input clk, en, ck, f, input [7:0] a, output logic [7:0] q, r);
logic l, k; always_latch if (en) l = f; always_latch if (ck) k = l;
always @(posedge clk iff k) q <= q + a; always @(posedge clk iff l) r <= r + 1;
endmodule
