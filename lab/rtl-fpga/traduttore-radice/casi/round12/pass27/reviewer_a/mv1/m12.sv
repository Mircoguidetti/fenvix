module m12(input clk, input [7:0] a, b, output logic [7:0] o);
  always_comb begin automatic logic signed [7:0] t = -128; t = t + 0; o = a + (t / -8'sd1); end
endmodule
