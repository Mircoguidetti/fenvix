module m7(input clk, input [7:0] a, b, output logic [7:0] o);
  always_comb begin int t; t = 0; t = t * 2; o = (a + (b / t)) * 3; end
endmodule
