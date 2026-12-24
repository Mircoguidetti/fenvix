module i3(input [3:0] a, b, output logic [7:0] t, output logic [3:0] y);
  always_comb t[3:0] = a + 1;
  always_comb begin t[7:4] = t[3:0] ^ b; y = t[7:4] + t[3:0]; end
endmodule
