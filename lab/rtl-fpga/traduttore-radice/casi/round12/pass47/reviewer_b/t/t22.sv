module t22 #(parameter N = 64) (input logic clk, input logic [N*N*8-1:0] a, input logic [1:0] m, output logic [N*N*8-1:0] y); logic [7:0] t [N][N];
  always_comb for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) t[i][j] = m[0] ? a[(j*N+i)*8 +: 8] : a[(i*N+j)*8 +: 8];
  always_ff @(posedge clk) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) y[(i*N+j)*8 +: 8] <= m[1] ? t[N-1-i][j] : t[i][j];
endmodule
