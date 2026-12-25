module t(input clk, input [3:0][3:0] rq, output logic [3:0][3:0] g);
  always_comb for (int o = 0; o < 4; o++) begin g[o] = 0; for (int k = 0; k < 4; k++) if (rq[o][k] && g[o] == 0) g[o][k] = 1; end
endmodule
