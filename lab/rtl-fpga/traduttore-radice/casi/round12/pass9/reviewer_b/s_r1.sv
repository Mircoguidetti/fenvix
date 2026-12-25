module t(input clk, input [3:0][3:0] rq, input [3:0][1:0] p, output logic [3:0][3:0] g);
  always_comb for (int o = 0; o < 4; o++) begin g[o] = 0; for (int k = 0; k < 4; k++) begin automatic int i = (int'(p[o]) + k) % 4; if (rq[o][i] && g[o] == 0) g[o][i] = 1; end end
endmodule
