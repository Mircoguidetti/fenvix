module l5(input clk, input [3:0] a, output logic [3:0] q);
  wire hi = 1; logic x; always @(posedge hi) x <= 1;
  wire test = 0; wire c2 = test ? a[0] : clk;
  always_ff @(posedge c2) q <= q + a + x;
endmodule
