//C g01 clk=2
module marb #(parameter N = 8)(input clk, rst_n, input [N-1:0] r, input adv, output logic [N-1:0] g);
  logic [N-1:0][N-1:0] p; always_comb for (int i = 0; i < N; i++) begin g[i] = r[i]; for (int j = 0; j < N; j++) if (j != i && r[j] && p[j][i]) g[i] = 0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) p[i][j] <= i < j; else if (adv) for (int i = 0; i < N; i++) if (g[i]) for (int j = 0; j < N; j++) if (i != j) begin p[i][j] <= 0; p[j][i] <= 1; end
endmodule
module g01 #(parameter N = 32, K = 16)(input clk, rst_n, input [K-1:0][N-1:0] r, input [K-1:0] adv, output logic [K-1:0][N-1:0] g);
  for (genvar i = 0; i < K; i++) begin : a marb #(N) u(clk, rst_n, r[i], adv[i], g[i]); end
endmodule
