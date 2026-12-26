module c7(input clk, c2, input [3:0] a, output logic [3:0] q);
  logic g; always_latch if (~c2) g <= a[0]; wire gck = c2 & g;
  always_ff @(posedge clk iff gck) q <= q + a;
endmodule
