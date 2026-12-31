module t #(parameter M = 32, N = 32) (input logic clk, input logic [M-1:0][N-1:0] r, input logic [M-1:0][N-1:0][N-1:0] mat, output logic [M-1:0][N-1:0] q);
  logic [M-1:0][N-1:0] g;
  always_comb for (int o = 0; o < M; o++) for (int i = 0; i < N; i++) begin g[o][i] = r[o][i]; for (int j = 0; j < N; j++) if (j != i && r[o][j] && mat[o][j][i]) g[o][i] = 1'b0; end
  always_ff @(posedge clk) q <= g;
endmodule
