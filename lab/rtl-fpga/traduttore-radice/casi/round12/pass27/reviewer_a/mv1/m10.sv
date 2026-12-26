module m10(input clk, input [70:0] a, b, output logic [79:0] o);
  always_comb begin o = a; for (int i = 66; i < 90; i+=8) o = o + b[i +: 8] + 1; end
endmodule
