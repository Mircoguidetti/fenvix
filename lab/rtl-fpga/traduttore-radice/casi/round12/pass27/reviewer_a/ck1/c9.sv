module c9(input clk, c2, input [3:0] a, output logic [3:0] q);
  always_ff @(posedge clk iff c2, negedge c2) if (!c2) q <= 0; else q <= q + a;
endmodule
