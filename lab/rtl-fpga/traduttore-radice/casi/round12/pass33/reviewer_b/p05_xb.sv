module t #(parameter N = 16, W = 32)(input clk, rst, input [N-1:0] v, input [N-1:0][3:0] dst, input [N-1:0][W-1:0] d, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] o, output logic [N-1:0] rdy); logic [N-1:0][N-1:0] rq, g; logic [N-1:0][3:0] p;
  for (genvar o_ = 0; o_ < N; o_++) begin : a always_comb begin g[o_] = 0; for (int i = 0; i < N; i++) rq[o_][i] = v[i] && dst[i] == o_; for (int i = 0; i < N; i++) begin automatic int k = (p[o_] + i) % N; if (rq[o_][k] && g[o_] == 0) g[o_][k] = 1; end end
   always_ff @(posedge clk) begin ov[o_] <= |g[o_] & !rst; for (int i = 0; i < N; i++) if (g[o_][i]) o[o_] <= d[i]; if (rst) p[o_] <= 0; else for (int i = 0; i < N; i++) if (g[o_][i]) p[o_] <= i + 1; end end
  always_comb for (int i = 0; i < N; i++) rdy[i] = v[i] & g[dst[i]][i];
endmodule
