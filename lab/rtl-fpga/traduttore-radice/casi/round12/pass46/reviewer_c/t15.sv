module t15 #(parameter N = 16) (input logic clk, rst_n, en, clr, input logic signed [N-1:0][N-1:0][7:0] a, b, output logic signed [31:0] c [N][N]); // N x N x N products in one cycle
  logic signed [31:0] n [N][N]; always_comb for (int r = 0; r < N; r++) for (int k = 0; k < N; k++) begin n[r][k] = clr ? 0 : c[r][k]; for (int i = 0; i < N; i++) n[r][k] += $signed(a[r][i]) * $signed(b[i][k]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) c <= '{default: '0}; else if (en) c <= n; endmodule
