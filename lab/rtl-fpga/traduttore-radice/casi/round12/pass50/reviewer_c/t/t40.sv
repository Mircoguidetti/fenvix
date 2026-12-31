// 3D packed tensor, N rows x N columns x 4 bytes, moves in 4 directions, one byte written at a place, sums over rows
module t40 #(parameter int N = `ifdef SZ `SZ `else 8 `endif) (input logic clk, rst_n, input logic [2:0] op, input logic [N-1:0][3:0][7:0] d, input logic [$clog2(N)-1:0] x, y, input logic [1:0] b, input logic [7:0] w, output logic [N-1:0][3:0][7:0] o, output logic [15:0] s);
  logic [N-1:0][N-1:0][3:0][7:0] t; logic [15:0] q;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) t <= '0; else begin
    for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) for (int c = 0; c < 4; c++) begin if (op == 1) t[i][j][c] <= j == 0 ? d[i][c] : t[i][j-1][c]; else if (op == 2) t[i][j][c] <= i == 0 ? d[j][c] : t[i-1][j][c]; else if (op == 3 && j != 0) t[i][j-1][c] <= t[i][j][c]; end
    if (op == 4) t[y][x][b] <= w; end
  assign o = t[N-1]; always_comb begin q = 0; for (int i = 0; i < N; i++) q += 16'(t[i][x][b]); end always_ff @(posedge clk) s <= q;
endmodule
