module c11(input clk, c2, input [3:0] a, output logic [3:0] q);
  logic l; always_latch if (c2) l = a[1];
  logic k; always_latch if (l) k = a[2];
  always_ff @(posedge clk iff k) q <= q + a;
endmodule
