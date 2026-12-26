module m3(input clk, input [7:0] a, b, output logic [7:0] o);
  always_comb begin automatic logic [3:0] t; t = 0; if (a[0]) t = 0; o = a + (b % t); end
endmodule
