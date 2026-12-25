module a_sorted(input clk, input [3:0][7:0] d, output logic [7:0] o [0:3]);
  always_comb begin for (int i = 0; i < 4; i++) o[i] = d[i]; for (int i = 0; i < 3; i++) for (int j = 0; j < 3 - i; j++) if (o[j] > o[j+1]) begin automatic logic [7:0] t = o[j]; o[j] = o[j+1]; o[j+1] = t; end end
endmodule
