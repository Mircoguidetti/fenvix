module t #(parameter N = 16, W = 2, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [N-1:0][W-1:0] u; logic [N-1:0][W-1:0] v; logic [N-1:0][N-1:0][W-1:0] m; logic [W-1:0] n [N][N]; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[i]) return W'(i); if (!y[0]) continue; x = x << 1; end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[i]) return x + W'(i); if (!y[0]) continue; x = x << 1; end
    return x; endfunction
  always_comb begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) begin u[i] = 0; v[i] = 0; for (int j = 0; j < N; j++) begin m[i][j] = 0; n[i][j] = b[j]; end end for (int i0 = N - 1; i0 >= 0; i0--) begin for (int i1 = N - 1; i1 >= 0; i1--) begin u[i0] = ((done ? u[i0] : v[(N - 1 - i0)]) - (a[i1] & W'(1))); if ((i1 % 2 == int'(en) || (i1 > int'(cnt) || i0 % 2 == int'(en)))) begin if (((i0 % 2 == int'(en) && i1 < int'(q)) && i1 % 2 == int'(en))) continue; if (k == p) break; if (g[(i0 + 1) % N][i1]) break; end else begin cnt = cnt + 1; n[i0][int'(k) % N][0] = clr; end if (i1 % 2 == int'(en)) begin cnt = cnt + 1; k = L'(t); if (g[i1][i0]) break; end else begin if (i1 <= int'(p)) continue; if (cnt > 0) continue; end end if (cnt > 2) break; end k = L'(W'(2)); for (int i0 = 0; i0 < N; i0++) begin if (done) break; u[i0] = W'(i0); for (int i1 = N - 1; i1 >= 0; i1--) begin if ((clr && i1 > int'(q))) break; if (!((g[i0][i0] && g[i0][i0]))) begin cnt = cnt + 1; end end end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
