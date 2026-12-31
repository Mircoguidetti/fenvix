// load store queue: store-to-load forwarding byte by byte, 32 entries, 4 ports, ages with wrap bit
module t #(parameter Q = 32, P = 4, A = 16, L = $clog2(Q)) (input logic clk, rst_n, input logic [P-1:0] sv, input logic [P-1:0][A-1:0] sa, input logic [P-1:0][7:0] sb, input logic [P-1:0][63:0] sd, input logic [2:0] ret, input logic [P-1:0] lv, input logic [P-1:0][A-1:0] la, input logic [P-1:0][L:0] ltag, output logic [P-1:0][63:0] ld, output logic [P-1:0][7:0] lh, output logic full, output logic [L:0] h, tl);
  typedef struct packed { logic v; logic [A-1:3] a; logic [7:0] b; logic [7:0][7:0] d; } st_t; st_t q [Q]; logic [L:0] cnt; assign cnt = tl - h, full = cnt > Q - P;
  function automatic logic older(input logic [L:0] x, y); return (x[L] == y[L]) ? x[L-1:0] < y[L-1:0] : x[L-1:0] > y[L-1:0]; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h <= '0; tl <= '0; for (int i = 0; i < Q; i++) q[i].v <= 1'b0; end else begin automatic logic [L:0] n = tl;
    for (int r = 0; r < 4; r++) if (r < ret && r < cnt) q[L'(h + r)].v <= 1'b0; h <= h + (ret > cnt ? cnt : (L+1)'(ret));
    if (!full) for (int p = 0; p < P; p++) if (sv[p]) begin q[n[L-1:0]] <= '{1'b1, sa[p][A-1:3], sb[p], sd[p]}; n = n + 1'b1; end tl <= n; end
  always_comb for (int p = 0; p < P; p++) begin ld[p] = '0; lh[p] = '0; for (int k = 0; k < Q; k++) begin automatic logic [L:0] t = h + (L+1)'(k); if (k < cnt && older(t, ltag[p]) && q[t[L-1:0]].v && q[t[L-1:0]].a == la[p][A-1:3] && lv[p]) for (int b = 0; b < 8; b++) if (q[t[L-1:0]].b[b]) begin ld[p][8*b+:8] = q[t[L-1:0]].d[b]; lh[p][b] = 1'b1; end end end
endmodule
