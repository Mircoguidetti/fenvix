module t #(parameter N = 16, W = 4, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [N-1:0][W-1:0] u; logic [N-1:0][W-1:0] v; logic [N-1:0][W-1:0] m [N]; logic [N-1:0][W-1:0] n [N]; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) return x + W'(i); if (!y[0]) continue; x = x ^ W'(i); end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[i]) return x + W'(i); if (x == 0) return 1; x = x ^ W'(i); end
    return x; endfunction
  always_ff @(posedge clk) begin cnt = 0; done = 0; t = 0; k = p; for (int i0 = 1; i0 < N; i0++) begin done = 1; if (((cnt > 3 && en) || g[i0][i0])) continue; if (!(k == p)) begin if (i0 <= int'(p)) begin if (i0 <= int'(q)) break; if (k == p) break; end else begin cnt = cnt + 1; cnt = cnt + 1; end end else begin u[i0] = u[6]; n[(N - 1 - i0)][i0] = a[i0]; end end for (int i0 = N - 1; i0 >= 0; i0--) begin if (k == p) break; k = L'(n[i0][4]); for (int i1 = N - 1; i1 >= 0; i1--) begin if ((t >= W'(i0) && h[int'(k) % N])) continue; if (g[int'(p) % N][i1]) begin if (t == 0) break; cnt = cnt + 1; t = (W'(i0) ^ W'(15)); end end end k = L'(W'(f1(b[int'(p) % N], k))); for (int i0 = 0; i0 < N; i0++) begin if (i0 >= int'(p)) continue; k = L'(W'(10)); u[7] = m[11][(N - 1 - i0)]; end if (!rst_n) begin for (int i = 0; i < N; i++) u[i] = 0; for (int i = 0; i < N; i++) v[i] = 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) m[i][j] = 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) n[i][j] = 0; end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
