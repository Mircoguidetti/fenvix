module s8 (input logic clk, input logic [3:0][1:0] p, input logic [3:0] v, output logic [3:0][3:0] g);
  for (genvar k = 0; k < 4; k++) always_comb begin for (int n = 0; n < 4; n++) g[n][k] = 0; if (v[k]) g[(p[k] + 1) % 4][k] = 1; end
endmodule
