module t #(parameter N = 16, W = 3, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [W-1:0] u [N]; logic [N-1:0][W-1:0] v; logic [W-1:0] m [N][N]; logic [N-1:0][N-1:0][W-1:0] n; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) return W'(i);  x = x << 1; end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[i]) return W'(i); if (!y[0]) continue; x = x ^ W'(i); end
    return x; endfunction
  always_comb begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) begin u[i] = 0; v[i] = 0; for (int j = 0; j < N; j++) begin m[i][j] = a[i]; n[i][j] = b[j]; end end n[int'(p) % N][int'(p) % N] = (!(k == p) ? (u[int'(p) % N] < v[int'(p) % N] ? a[int'(p) % N] : W'(6)) : v[int'(p) % N]); u[int'(p) % N] = n[int'(p) % N][int'(k) % N]; for (int i0 = 0; i0 < N; i0++) begin cnt = cnt + 1; if (((done || g[i0][i0]) && k == p)) begin cnt = cnt + 1; break; end if ((clr || (cnt > 0 && cnt > 2))) begin k = L'(((clr || done) ? v[(i0 + 2) % N] : t)); if (i0 == int'(p)) begin u[(i0 + 1) % N][2] = W'(i0) < W'(1); end else begin cnt = cnt + 1; cnt = cnt + 1; cnt = cnt + 1; end end else if (i0 < int'(cnt)) begin if ((b[(N - 1 - i0)] != t || h[i0])) begin if ((!(u[(N - 1 - i0)] == a[int'(p) % N]) || (g[i0][i0] || i0 > int'(cnt)))) continue; if (!(done)) continue; end else begin done = 0; if (g[int'(p) % N][i0]) break; end for (int i1 = 0; i1 < N; i1++) begin n[(N - 1 - i1)][7] = t; cnt = cnt + 1; n[i1][int'(k) % N] = W'(1); k = L'(t); end end else begin cnt = cnt + 1; end end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
