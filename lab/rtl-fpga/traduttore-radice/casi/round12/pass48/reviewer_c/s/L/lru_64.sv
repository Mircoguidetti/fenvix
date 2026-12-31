module t #(parameter N = 64, L = $clog2(N)) (input logic clk, rst_n, input logic [3:0] tv, input logic [3:0][L-1:0] ti, input logic [N-1:0] lk, output logic [N-1:0] o, output logic ok);
  logic [N-1:0][N-1:0] m, n; always_comb begin n = m; for (int p = 0; p < 4; p++) if (tv[p]) for (int i = 0; i < N; i++) begin n[ti[p]][i] = 1'b1; n[i][ti[p]] = 1'b0; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) m[i][j] <= i > j; else m <= n;
  always_comb begin for (int i = 0; i < N; i++) o[i] = !lk[i] && (m[i] & ~lk & ~(N'(1) << i)) == 0; ok = |o; end
endmodule
