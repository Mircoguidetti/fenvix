module c5(input clk, input [3:0] a, output logic [3:0] q, r);
  wire hi = 1; 
  logic x; always @(hi or a) q = a + 1;
  always @(posedge hi) x <= 1;
  always_ff @(posedge clk) if (x) r <= a;
endmodule
