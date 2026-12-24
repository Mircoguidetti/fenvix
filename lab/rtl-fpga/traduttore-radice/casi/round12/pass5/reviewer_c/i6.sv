module i6(input [7:0] g, input inv, output logic [7:0] b, output logic p);
  always_comb begin b[7] = g[7]; for (int i = 6; i >= 0; i--) b[i] = b[i+1] ^ g[i]; if (inv) b = ~b; p = ^b; end
endmodule
