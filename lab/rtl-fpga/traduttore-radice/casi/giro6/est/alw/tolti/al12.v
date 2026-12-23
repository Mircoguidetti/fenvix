module al12 #(parameter L=0)(input clk, input a, output reg q);
  reg eop;
  generate if (L) always @(*) eop = a; else                         endgenerate
  always @(posedge clk) q <= ~eop;
endmodule
