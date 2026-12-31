module t #(parameter N = 16, W = 2, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [W-1:0] u [N]; logic [N-1:0][W-1:0] v; logic [N-1:0] m [N][W]; logic [N-1:0][N-1:0][W-1:0] n; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) break; if (!y[0]) continue; x = x << 1; end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[W-1-i] && y[0]) break; if (x == 0) return 1; x = x ^ W'(i); end
    return x; endfunction
  always_ff @(posedge clk) if (!rst_n) begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) u[i] = 0; for (int i = 0; i < N; i++) v[i] = 0; for (int i = 0; i < N; i++) for (int z = 0; z < W; z++) m[i][z] = 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) n[i][j] = 0; end else begin cnt = 0; done = 0; t = 0; k = p; for (int i0 = 0; i0 < N; i0++) begin for (int i1 = N - 1; i1 >= 0; i1--) begin if (i0 % 2 == int'(en)) continue; k = L'((u[(N - 1 - i1)] & u[i1])); if (!(h[(N - 1 - i1)])) begin done = 0; if (i0 > int'(q)) continue; cnt = cnt + 1; end done = en; end if (clr) break; end if (t < t) begin t = (t + (t + a[int'(p) % N])); end for (int i0 = 0; i0 < N; i0++) begin k = L'((W'(3) | v[(N - 1 - i0)])); m[15][1][4] = i0 <= int'(cnt); for (int i1 = 0; i1 < N; i1++) begin if (h[i1]) begin if (((clr || g[i1][(N - 1 - i0)]) && i1 > int'(p))) break; end else begin cnt = cnt + 1; end k = L'(u[1]); v[int'(p) % N] = W'(i0); end end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = 0; for (int y = 0; y < W; y++) zm[i][j][y] = m[i][y][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
