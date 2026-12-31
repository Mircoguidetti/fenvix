module t #(parameter N = 128, W = 8, L = $clog2(N)) (input logic clk, rst_n, vld, input logic [N-1:0] ma, mb, input logic [N-1:0][W-1:0] a, b, output logic [N-1:0][W-1:0] qa, qb, output logic [L:0] cnt, output logic signed [2*W+L-1:0] dot, output logic [N-1:0][W-1:0] ex);
  logic [N-1:0] m; logic [L:0] pre [N+1], pa [N+1], pb [N+1]; logic [N-1:0][W-1:0] ca, cb, xa, xb;
  assign m = ma & mb;
  always_comb begin pre[0] = '0; pa[0] = '0; pb[0] = '0; for (int i = 0; i < N; i++) begin pre[i+1] = pre[i] + (L+1)'(m[i]); pa[i+1] = pa[i] + (L+1)'(ma[i]); pb[i+1] = pb[i] + (L+1)'(mb[i]); end end
  always_comb begin xa = '0; xb = '0; for (int i = 0; i < N; i++) begin if (ma[i]) xa[i] = a[pa[i][L-1:0]]; if (mb[i]) xb[i] = b[pb[i][L-1:0]]; end end
  always_comb begin ca = '0; cb = '0; for (int i = 0; i < N; i++) if (m[i]) begin ca[pre[i][L-1:0]] = xa[i]; cb[pre[i][L-1:0]] = xb[i]; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin qa <= '0; qb <= '0; cnt <= '0; end else if (vld) begin qa <= ca; qb <= cb; cnt <= pre[N]; end
  always_ff @(posedge clk) begin automatic logic signed [2*W+L-1:0] s = '0; for (int i = 0; i < N; i++) if (i < cnt) s += $signed(qa[i]) * $signed(qb[i]); dot <= s; end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) ex[i] <= m[i] ? qa[pre[i][L-1:0]] : '0;
endmodule
