module t #(parameter N = 24, W = 24, S = 2) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [W-1:0] st [S+1][N];
  always_ff @(posedge clk) begin for (int k = 0; k < N; k++) st[0][k] <= d[k]; for (int s = 0; s < S; s++) begin for (int k = 0; k < N; k++) st[s+1][k][W-1] <= '0;
    for (int k = 0; k < N/2; k++) begin if (v[k]) st[s+1][k + (c[s][(2*k) % N] ? N/2 : 0)] <= st[s][2*k] + d[k]; else st[s+1][k] <= d[k]; end
    for (int k = 0; k < N/2; k++) begin if ((st[s][k] > d[k])) st[s+1][32'(^st[s][k]) * (N/2) + k] <= st[s][k]; end
    for (int k = 0; k < N/2; k++) begin if ((st[s][2*k] > d[2*k])) st[s+1][2*k + 32'(st[s][2*k][0])] <= d[2*k]; else st[s+1][2*k] <= d[k]; end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
