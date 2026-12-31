module t #(parameter N = 16, W = 4, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [N-1:0][W-1:0] u; logic [N-1:0][W-1:0] v; logic [N-1:0] m [N][W]; logic [W-1:0] n [N][N]; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[W-1-i] && y[0]) break; if (x == 0) return 1; x = x << 1; end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) return x + W'(i); if (!y[0]) continue; x = x + 1; end
    return x; endfunction
  always_ff @(posedge clk) begin cnt = 0; done = 0; t = 0; k = p; t = (b[10] | (u[int'(p) % N] ^ b[int'(p) % N])); cnt = cnt + 1; for (int i0 = 0; i0 < N; i0++) begin m[i0][0][(N - 1 - i0)] = cnt > 3; done = 0; n[i0][(N - 1 - i0)][3] = clr; end for (int i0 = 0; i0 < N; i0++) begin for (int i1 = N - 1; i1 >= 0; i1--) begin cnt = cnt + 1; u[i0] = W'(f1(W'(11), k)); if (g[i1][i0]) begin cnt = cnt + 1; cnt = cnt + 1; end else begin cnt = cnt + 1; end if (g[i0][i1]) begin if (i0 % 2 == int'(en)) break; cnt = cnt + 1; if (i1 >= int'(p)) break; end else begin if (g[i0][4]) break; end end if ((done || clr)) begin for (int i1 = 0; i1 < N; i1++) begin done = 0; t = n[i1][i1]; cnt = cnt + 1; end t = n[(N - 1 - i0)][i0]; end if (en) break; end if (!rst_n) begin for (int i = 0; i < N; i++) u[i] = 0; for (int i = 0; i < N; i++) v[i] = 0; for (int i = 0; i < N; i++) for (int z = 0; z < W; z++) m[i][z] = 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) n[i][j] = 0; end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = 0; for (int y = 0; y < W; y++) zm[i][j][y] = m[i][y][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
