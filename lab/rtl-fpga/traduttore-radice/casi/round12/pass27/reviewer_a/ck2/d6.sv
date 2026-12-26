module d6(input clka, clkb, input [7:0] d, output logic [7:0] q, r);
  logic a1, b1; always_ff @(posedge clka) a1 <= ~a1; always_ff @(negedge clka) b1 <= a1; wire x = a1 ^ b1;
  always_ff @(posedge x) q <= d; always_ff @(posedge clkb iff a1) r <= q + d;
endmodule
