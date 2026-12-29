module a05 #(parameter N = 5, W = 16) (input clk, input rst, input [N-1:0] v, input [N-1:0][W-1:0] d, input [N-1:0][2:0] dst, output logic [N-1:0] r, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] od, input [N-1:0] ord);
 logic [N-1:0][2:0] p; logic [N-1:0][N-1:0] g;
 always_comb begin g = '0; r = '0; for (int o = 0; o < N; o++) begin automatic logic hit = 0; for (int k = 0; k < N; k++) begin automatic int i = (k + p[o]) % N; if (!hit && v[i] && dst[i] == o) begin hit = 1; g[o][i] = 1; end end
  for (int i = 0; i < N; i++) if (g[o][i] && (ord[o] || !ov[o])) r[i] = 1; end end
 always_ff @(posedge clk) if (rst) begin p <= '0; ov <= '0; end else for (int o = 0; o < N; o++) if (ord[o] || !ov[o]) begin ov[o] <= |g[o]; for (int i = 0; i < N; i++) if (g[o][i]) begin od[o] <= d[i]; p[o] <= i == N-1 ? 0 : 3'(i + 1); end end
endmodule
