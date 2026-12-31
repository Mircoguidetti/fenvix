module t #(parameter N = 16, W = 2, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [N-1:0][W-1:0] u; logic [W-1:0] v [N]; logic [N-1:0][W-1:0] m [N]; logic [W-1:0] n [N][N]; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) return W'(i);  x = {x[0], x[W-1:1]}; end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[W-1-i] && y[0]) break; if (x == 0) return 1; x = x ^ W'(i); end
    return x; endfunction
  always_comb begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) begin u[i] = 0; v[i] = 0; for (int j = 0; j < N; j++) begin m[i][j] = b[j]; n[i][j] = 0; end end m[int'(p) % N][int'(p) % N] = u[int'(k) % N]; for (int i0 = N - 1; i0 >= 0; i0--) begin for (int i1 = 0; i1 < N; i1++) begin if ((clr && g[i0][i1])) begin t = W'(f0(W'(i0), p)); end else begin cnt = cnt + 1; end m[int'(p) % N][7] = ((W'(i1) ^ W'(i0)) ^ (v[(N - 1 - i0)] != u[(i1 + 2) % N] ? t : W'(i0))); end if ((!(i0 == int'(p)) && (k == p && done))) continue; end for (int i0 = N - 1; i0 >= 0; i0--) begin t = (g[int'(k) % N][i0] ? n[i0][int'(k) % N] : a[int'(k) % N]); n[i0][i0] = (v[i0] + a[int'(k) % N]); end for (int i0 = 0; i0 < N; i0++) begin if (t == 0) continue; if (!(en)) begin if (i0 < int'(p)) begin if (clr) break; end else begin k = L'(W'(f1(t, k))); end if (i0 % 2 == int'(en)) break; end else begin v[i0] = (cnt > 3 ? (a[i0] ^ v[(i0 + 2) % N]) : n[i0][int'(p) % N]); m[int'(p) % N][i0] = m[int'(k) % N][i0]; end n[i0][(N - 1 - i0)][1] = t == 0; end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
