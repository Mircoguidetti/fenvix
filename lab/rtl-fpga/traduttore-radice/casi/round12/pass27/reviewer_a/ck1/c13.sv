module c13(input clk, c2, input f, input [3:0] a, output logic [3:0] q, r);
  wire t = f | (c2 & f); always_ff @(posedge t) q <= q + a;
  always_ff @(posedge clk) r <= q;
endmodule
