module d9(input clka, clkb, en, input [7:0] d, output logic [7:0] q, r);
  always_ff @(posedge clka) if (clkb) q <= d; always_ff @(posedge clkb iff !clka) r <= q;
endmodule
