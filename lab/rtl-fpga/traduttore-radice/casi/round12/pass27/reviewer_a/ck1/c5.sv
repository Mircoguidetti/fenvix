module c5(input clk, c2, input [3:0] a, output logic [3:0] q);
  typedef struct packed {logic x; logic y;} s_t; s_t s; always_comb begin s.x = c2 & a[0]; s.y = clk; end
  always_ff @(posedge clk iff s.x) q <= q + a;
endmodule
