module c10(input clk, c2, input [3:0] a, output logic [3:0] q);
  logic l = 1; always_latch if (0) l = 0;
  always_ff @(posedge clk iff (c2 | l)) q <= q + a;
endmodule
