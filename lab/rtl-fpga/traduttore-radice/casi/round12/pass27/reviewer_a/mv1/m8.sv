module m8(input clk, input [7:0] a, b, output logic [7:0] o);
  always_comb begin o = a; for (int i = 0; i < 3; i++) o = o + (b % i) + 1; end
endmodule
