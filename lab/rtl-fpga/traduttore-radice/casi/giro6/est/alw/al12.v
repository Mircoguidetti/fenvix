// stesso di ax.v ma generate con parole chiave senza begin/end
module al12 #(parameter L=0)(input clk, input a, output reg q);
  reg eop;
  generate if (L) always @(*) eop = a; else always @(*) eop = 1'b1; endgenerate
  always @(posedge clk) q <= ~eop;
endmodule
