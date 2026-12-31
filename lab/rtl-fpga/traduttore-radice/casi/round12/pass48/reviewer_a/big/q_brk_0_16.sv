module t #(parameter N = 16, W = 3, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [N-1:0][W-1:0] u; logic [W-1:0] v [N]; logic [W-1:0] m [N][N]; logic [N-1:0][N-1:0][W-1:0] n; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) return x + W'(i); if (!y[0]) continue; x = x + 1; end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[W-1-i] && y[0]) return W'(i); if (x == 0) return 1; x = x << 1; end
    return x; endfunction
  always_comb begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) begin u[i] = a[i]; v[i] = a[i]; for (int j = 0; j < N; j++) begin m[i][j] = b[j]; n[i][j] = 0; end end done = 1; for (int i0 = N - 1; i0 >= 0; i0--) begin if (!(en)) continue; if (clr) begin if (cnt > 2) break; end if (en) begin m[int'(p) % N][(N - 1 - i0)] = m[2][8]; u[i0] = m[(N - 1 - i0)][int'(p) % N]; end if (t == 0) break; end for (int i0 = 0; i0 < N; i0++) begin u[4][2] = i0 <= int'(p); if (t == 0) break; if (!(W'(2) >= u[(N - 1 - i0)])) continue; end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
