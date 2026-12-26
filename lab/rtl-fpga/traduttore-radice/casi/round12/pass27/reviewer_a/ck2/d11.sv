module d11(input clka, clkb, en, input [7:0] d, output logic [7:0] q, r);
  logic t; always_latch if (en) t = d[0]; logic u; always_latch if (t & clka) u = d[1]; always_ff @(posedge clkb iff u) q <= q + d; always_ff @(posedge u iff t) r <= q;
endmodule
