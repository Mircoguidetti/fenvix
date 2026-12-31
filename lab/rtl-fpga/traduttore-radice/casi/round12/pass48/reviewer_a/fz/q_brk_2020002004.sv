module q_brk_2020002004 #(parameter N = 3, W = 3, L = 3) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [N-1:0][W-1:0] u; logic [W-1:0] v [N]; logic [N-1:0][N-1:0][W-1:0] m; logic [N-1:0][W-1:0] n [N]; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) break; if (x == 0) return 1; x = x ^ W'(i); end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[W-1-i] && y[0]) break;  x = {x[0], x[W-1:1]}; end
    return x; endfunction
  always_comb begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) begin u[i] = 0; v[i] = a[i]; for (int j = 0; j < N; j++) begin m[i][j] = 0; n[i][j] = b[j]; end end for (int i0 = 0; i0 < N; i0++) begin cnt = cnt + 1; if (i0 == int'(p)) begin if (g[i0][i0]) break; end else begin if ((k == p && (g[i0][int'(k) % N] || clr))) begin done = done; end end end for (int i0 = N - 1; i0 >= 0; i0--) begin for (int i1 = i0; i1 < N; i1++) begin t = u[(i1 + 2) % N]; if (i0 < int'(p)) begin if (en) break; end if ((!(i1 >= int'(cnt)) && g[i1][i1])) begin cnt = cnt + 1; cnt = cnt + 1; cnt = cnt + 1; end end if (i0 % 2 == int'(en)) continue; end for (int i0 = 0; i0 < N; i0++) begin u[i0] = m[i0][(i0 + 2) % N]; if (en) begin if (i0 >= int'(cnt)) break; end else begin if (i0 < int'(q)) begin cnt = cnt + 1; end end for (int i1 = 0; i1 < N; i1++) begin m[0][i1] = v[i0]; u[1] = (W'(0) & (v[i1] - W'(2))); if (i1 % 2 == int'(en)) begin cnt = cnt + 1; if ((k == p || h[(N - 1 - i1)])) begin cnt = cnt + 1; continue; end cnt = cnt + 1; end end end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
