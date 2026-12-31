// least recently used matrices, one for each output: whoever wins goes last
module t #(parameter M = 16, N = 16) (input logic clk, rst_n, input logic [M-1:0][N-1:0] g, input logic [M-1:0] en, output logic [M-1:0][N-1:0][N-1:0] mat);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int o = 0; o < M; o++) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) mat[o][i][j] <= i < j; end
    else for (int o = 0; o < M; o++) for (int i = 0; i < N; i++) if (g[o][i] && en[o]) for (int j = 0; j < N; j++) if (j != i) begin mat[o][i][j] <= 1'b0; mat[o][j][i] <= 1'b1; end
endmodule
