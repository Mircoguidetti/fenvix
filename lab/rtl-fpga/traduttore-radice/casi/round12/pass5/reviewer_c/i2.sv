module i2(input [3:0] a, b, output logic [7:0] t, output logic [7:0] y);
  always_comb t[3:0] = a + 1;
  always_comb begin t[7:4] = b; y = t; end
endmodule
