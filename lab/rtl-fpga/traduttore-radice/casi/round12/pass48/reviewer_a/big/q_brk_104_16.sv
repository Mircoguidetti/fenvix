module t #(parameter N = 16, W = 2, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [N-1:0][W-1:0] u; logic [W-1:0] v [N]; logic [N-1:0][W-1:0] m [N]; logic [N-1:0][N-1:0][W-1:0] n; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[i]) break; if (x == 0) return 1; x = x ^ W'(i); end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) return x + W'(i);  x = x << 1; end
    return x; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) u[i] <= 0; for (int i = 0; i < N; i++) v[i] <= 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) m[i][j] <= 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) n[i][j] <= 0; end else begin cnt = 0; done = 0; t = 0; k = p; t = v[int'(p) % N]; for (int i0 = 0; i0 < N; i0++) begin for (int i1 = N - 1; i1 >= 0; i1--) begin if (!((k == p && cnt > 0))) begin cnt = cnt + 1; end if (!(!(i1 < int'(p)))) break; end k = L'(b[6]); for (int i1 = N - 1; i1 >= i0; i1--) begin if ((g[int'(k) % N][i1] || !(h[int'(k) % N]))) begin cnt = cnt + 1; cnt = cnt + 1; t = W'(i0); end u[int'(k) % N] <= a[i1]; if (i1 > int'(q)) begin u[int'(p) % N][0] <= t == 0; cnt = cnt + 1; if (!(cnt > 0)) continue; end else begin cnt = cnt + 1; cnt = cnt + 1; end end done = 0; end for (int i0 = 0; i0 < N; i0++) begin if (en) break; done = 0; if ((t == 0 || (k == p || t != t))) begin for (int i1 = 0; i1 < N; i1++) begin m[(i1 + 1) % N][(i1 + 2) % N] <= n[int'(p) % N][i1]; v[int'(k) % N] <= n[6][i1]; t = W'(f1(v[1], p)); if (W'(i0) >= v[i0]) break; end end end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
