module t #(parameter N = 24, W = 11, S = 3) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [W-1:0] st [S+1][N];
  always_ff @(posedge clk) begin for (int k = 0; k < N; k++) st[0][k] <= d[k]; for (int s = 0; s < S; s++) begin for (int k = 0; k < N; k++) if (c[s][k]) st[s+1][k] <= d[k];
    for (int k = 0; k < N/2; k++) begin if (c[s][(k + N/2) % N]) st[s+1][k + (st[s][k + N/2][0] ? N/2 : 0)] <= d[2*k]; end
    for (int k = 0; k < N/2; k++) begin if (st[s][2*k + 1][W-1]) st[s+1][k + (st[s][2*k + 1][s+1] ? N/2 : 0)] <= d[2*k]; end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
