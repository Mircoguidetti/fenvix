module t(input clk, input [3:0][1:0] s, input [3:0] en, output logic [3:0] g [4], output logic [3:0] p);
  always_comb for (int o = 0; o < 4; o++) begin g[o] = 0; if (en[o]) g[o][s[o]] = 1; p[o] = ^g[o]; end
endmodule
