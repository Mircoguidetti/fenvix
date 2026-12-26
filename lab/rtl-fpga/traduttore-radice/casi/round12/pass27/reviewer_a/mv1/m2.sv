module m2(input clk, input [7:0] a, b, output logic [7:0] o);
  always_comb begin automatic logic [3:0] t = 3; t = t & 4; o = a + (b % t); end
endmodule
