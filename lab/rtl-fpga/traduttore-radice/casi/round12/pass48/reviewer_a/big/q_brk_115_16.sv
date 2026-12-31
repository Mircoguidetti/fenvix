module t #(parameter N = 16, W = 4, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [N-1:0][W-1:0] u; logic [W-1:0] v [N]; logic [N-1:0][W-1:0] m [N]; logic [N-1:0][W-1:0] n [N]; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[W-1-i] && y[0]) return x + W'(i); if (x == 0) return 1; x = {x[0], x[W-1:1]}; end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[i]) return x + W'(i); if (x == 0) return 1; x = x + 1; end
    return x; endfunction
  always_ff @(posedge clk) if (!rst_n) begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) u[i] = 0; for (int i = 0; i < N; i++) v[i] = 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) m[i][j] <= 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) n[i][j] <= 0; end else begin cnt = 0; done = 0; t = 0; k = p; cnt = cnt + 1; for (int i0 = N - 1; i0 >= 0; i0--) begin m[i0][i0][3] <= cnt > 3; if (done) begin cnt = cnt + 1; continue; end for (int i1 = 0; i1 < N; i1++) begin cnt = cnt + 1; k = L'((t | W'(i1))); if (i1 % 2 == int'(en)) begin cnt = cnt + 1; end end v[i0] = ((W'(i0) | W'(5)) & b[i0]); end for (int i0 = 0; i0 < N; i0++) begin for (int i1 = 0; i1 < N; i1++) begin if ((t == 0 && clr)) begin if (i0 == int'(q)) continue; cnt = cnt + 1; cnt = cnt + 1; end else if (cnt > 3) begin cnt = cnt + 1; end else begin cnt = cnt + 1; end if (a[int'(k) % N] < W'(i1)) continue; if (!(i1 < int'(cnt))) break; end if (en) break; if ((g[int'(k) % N][i0] || (done && i0 >= int'(cnt)))) break; end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
