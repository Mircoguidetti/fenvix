module c12(input clk, c2, input [3:0] a, output logic [3:0] q);
  always @(posedge clk) if (c2) q <= q + a;
endmodule
