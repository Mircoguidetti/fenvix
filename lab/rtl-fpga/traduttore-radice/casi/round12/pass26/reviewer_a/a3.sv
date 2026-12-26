module a3(input clk, input [3:0] i, output logic [3:0][3:0] v, u, output logic [3:0][3:0] w);
  always_comb begin v = 0; v[1][4] = i[0]; end
  always_comb begin u = 0; u[1][4 +: 2] = i[1:0]; end
  always_comb begin w = 0; w[1][5:4] = i[1:0]; end
endmodule
