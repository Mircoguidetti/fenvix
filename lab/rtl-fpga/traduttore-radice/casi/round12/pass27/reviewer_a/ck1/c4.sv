module c4(input clk, c2, input [3:0] a, output logic [3:0] q);
  wire w = c2; wire [1:0] v = {w, a[0]};
  always_ff @(posedge clk iff v[1]) q <= q + a;
endmodule
