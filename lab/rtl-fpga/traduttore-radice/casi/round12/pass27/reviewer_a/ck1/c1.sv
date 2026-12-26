module c1(input clk, en, input [3:0] a, output logic [3:0] q, r);
  logic l; always_latch if (!clk) l = a[0];
  always_ff @(posedge clk iff l) q <= q + a;
  always_ff @(posedge en iff clk) r <= r + a;
endmodule
