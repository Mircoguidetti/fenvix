module m9(input clk, input [7:0] a, b, output logic [7:0] o);
  always_comb begin o = a; for (int i = 6; i < 9; i++) o = o + b[i +: 2] + 1; end
endmodule
