// issue queue 48 entries: wakeup 6 buses, age matrix N x N, select 4 oldest one after the other
module t08_96 #(parameter N = 96, B = 6, S = 4) (input logic clk, rst, input logic [1:0] av, input logic [1:0][6:0] a1, a2, ad, input logic [B-1:0] wv, input logic [B-1:0][6:0] wt, output logic [S-1:0] iv, output logic [S-1:0][6:0] id, output logic rdy);
  logic [N-1:0] v, r1, r2; logic [6:0] t1 [N], t2 [N], td [N]; logic [N-1:0][N-1:0] old; logic [S-1:0][N-1:0] g; logic [1:0][N-1:0] w;
  always_comb begin logic [N-1:0] c; c = v & r1 & r2; for (int s = 0; s < S; s++) begin id[s] = '0; for (int i = 0; i < N; i++) begin g[s][i] = c[i] & ~|(c & old[i]); if (g[s][i]) id[s] |= td[i]; end iv[s] = |g[s]; c &= ~g[s]; end end
  always_comb begin logic [N-1:0] f; f = ~v; for (int k = 0; k < 2; k++) begin w[k] = f & (~f + 1'b1); f &= ~w[k]; end rdy = |w[1]; end
  always_ff @(posedge clk) begin for (int i = 0; i < N; i++) begin for (int b = 0; b < B; b++) if (wv[b]) begin if (t1[i] == wt[b]) r1[i] <= 1; if (t2[i] == wt[b]) r2[i] <= 1; end
      for (int s = 0; s < S; s++) if (g[s][i]) begin v[i] <= 0; for (int j = 0; j < N; j++) old[j][i] <= 0; end
      for (int k = 0; k < 2; k++) if (av[k] && rdy && w[k][i]) begin v[i] <= 1; t1[i] <= a1[k]; t2[i] <= a2[k]; td[i] <= ad[k]; r1[i] <= 0; r2[i] <= 0; old[i] <= v | (k == 1 ? w[0] : '0); end end
    if (rst) begin v <= '0; old <= '0; end end
endmodule
