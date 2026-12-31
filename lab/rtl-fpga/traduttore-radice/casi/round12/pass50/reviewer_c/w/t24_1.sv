`define SZ 1
// tensor window H x W x C in one packed array, shifts in 3 directions, zero padding, element loads, reductions over C
module t24 #(parameter int N = `ifdef SZ `SZ `else 4 `endif, C = 4) (input logic clk, input logic [2:0] op, input logic [N-1:0][C-1:0][7:0] d, input logic [$clog2(N)-1:0] y, x, input logic [C-1:0][7:0] e, output logic [N-1:0][C-1:0][7:0] o, output logic [N-1:0][N-1:0] nz);
  logic [N-1:0][N-1:0][C-1:0][7:0] t; always_ff @(posedge clk) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) for (int c = 0; c < C; c++) case (op) 1: t[i][j][c] <= i == 0 ? d[j][c] : t[i-1][j][c]; 2: t[i][j][c] <= j == 0 ? d[i][c] : t[i][j-1][c]; 3: t[i][j][c] <= t[i][j][(c + 1) % C]; 4: if (i == y && j == x) t[i][j][c] <= e[c]; 5: t[i][j][c] <= t[j][i][c]; 6: t[i][j][c] <= '0; default: ; endcase
  assign o = t[N-1]; always_comb for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) nz[i][j] = |t[i][j];
endmodule
