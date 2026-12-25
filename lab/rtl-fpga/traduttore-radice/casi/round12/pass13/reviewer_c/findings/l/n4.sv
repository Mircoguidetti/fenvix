module n4(input clk, input [3:0] a, output logic [3:0] q, z);
  wire off = 0; wire hi = ~off; logic x; always @(hi or off) x = 1; always @(posedge hi) z <= z + 1;
  always_ff @(posedge clk) q <= q + a + x;
endmodule
