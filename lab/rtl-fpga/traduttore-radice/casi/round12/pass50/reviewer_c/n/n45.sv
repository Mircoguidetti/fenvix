module n45 #(parameter int N = 8, C = 4) (input logic clk, input logic [2:0] op, input logic [N-1:0][C-1:0][7:0] d, output logic [N-1:0][C-1:0][7:0] o);
  logic [N-1:0][N-1:0][C-1:0][7:0] t; always_ff @(posedge clk) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) for (int c = 0; c < C; c++) t[i][j][c] <= j == 0 ? d[i][c] : t[i][j-1][c];
  assign o = t[N-1];
endmodule
