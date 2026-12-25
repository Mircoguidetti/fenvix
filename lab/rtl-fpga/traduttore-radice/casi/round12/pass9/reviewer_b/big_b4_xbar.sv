module t(input clk, input [15:0][31:0] d, input [15:0][3:0] s, input [15:0] v, output logic [15:0][31:0] q, output logic [15:0] ov);
  logic [15:0][15:0] rq, g; logic [15:0][3:0] p; 
  always_comb begin for (int o = 0; o < 16; o++) for (int i = 0; i < 16; i++) rq[o][i] = v[i] && s[i] == o; for (int o = 0; o < 16; o++) begin g[o] = 0; for (int k = 0; k < 16; k++) begin automatic int i = (int'(p[o]) + k) % 16; if (rq[o][i] && g[o] == 0) g[o][i] = 1; end end end
  always_ff @(posedge clk) for (int o = 0; o < 16; o++) begin ov[o] <= |g[o]; for (int i = 0; i < 16; i++) if (g[o][i]) begin q[o] <= d[i]; p[o] <= 4'(i + 1); end end
endmodule
