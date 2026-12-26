module d10(input clka, clkb, en, input [7:0] d, output logic [7:0] q, r);
  logic t; always_latch if (clka) t = clkb; always_ff @(posedge t) q <= q + d; always_ff @(negedge clkb iff t) r <= q;
endmodule
