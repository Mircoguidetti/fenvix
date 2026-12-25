module t(input clk, input [3:0][3:0] rq, input [3:0][1:0] p, output logic [3:0][3:0] g);
  always_comb for (int o = 0; o < 4; o++) begin g[o] = 0; for (int k = 0; k < 4; k++) if (rq[o][2'(p[o] + k)] && g[o] == 0) g[o][2'(p[o] + k)] = 1; end
endmodule
