module t #(parameter N = 16, W = 3, L = 4) (input logic clk, rst_n, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] h, input logic [N-1:0][N-1:0] g, input logic [L-1:0] p, q, output logic [N-1:0][W-1:0] o, output logic [N-1:0][N-1:0][W-1:0] zm, zn, output logic [3:0] c_, output logic [W-1:0] t_);
  logic [W-1:0] u [N]; logic [W-1:0] v [N]; logic [N-1:0][W-1:0] m [N]; logic [N-1:0][N-1:0][W-1:0] n; logic [3:0] cnt; logic done; logic [W-1:0] t; logic [L-1:0] k;
  function automatic logic [W-1:0] f0(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (i > int'(y)) return x + W'(i);  x = {x[0], x[W-1:1]}; end
    return x; endfunction
  function automatic logic [W-1:0] f1(input logic [W-1:0] x, input logic [L-1:0] y);
    for (int i = 0; i < W; i++) begin if (x[i]) return x + W'(i);  x = x << 1; end
    return x; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin cnt = 0; done = 0; t = 0; k = p; for (int i = 0; i < N; i++) u[i] <= 0; for (int i = 0; i < N; i++) v[i] <= 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) m[i][j] <= 0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) n[i][j] <= 0; end else begin cnt = 0; done = 0; t = 0; k = p; if (en) begin n[6][12] <= ((clr && k == p) ? m[int'(p) % N][int'(p) % N] : a[int'(p) % N]); end t = (m[int'(p) % N][int'(k) % N] & (W'(1) & t)); for (int i0 = 0; i0 < N; i0++) begin for (int i1 = N - 1; i1 >= 0; i1--) begin if (h[15]) begin u[(N - 1 - i1)] <= W'(0); t = ((t & b[int'(k) % N]) - (!(done) ? b[i1] : a[(N - 1 - i1)])); if (k == p) continue; end k = L'(W'(i1)); end done = b[int'(p) % N] != a[i0]; if (t >= W'(i0)) break; end end
  always_comb for (int i = 0; i < N; i++) begin o[i] = u[i] ^ v[i]; for (int j = 0; j < N; j++) begin zm[i][j] = m[i][j]; zn[i][j] = n[i][j]; end end
  assign c_ = cnt, t_ = t;
endmodule
