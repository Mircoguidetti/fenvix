module t #(parameter N = 24, W = 16, S = 3) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [W-1:0] st [S+1][N];
  always_ff @(posedge clk) if (en) begin for (int k = 0; k < N; k++) st[0][k] <= d[k]; for (int s = 0; s < S; s++) begin for (int k = 0; k < N; k++) if (c[s][k]) st[s+1][k] <= d[k];
    for (int k = 0; k < N/2; k++) begin if (v[k]) st[s+1][(2*k) ^ 32'(c[s][(2*k + 1) % N])] <= st[s][2*k + 1] + d[k]; else st[s+1][k] <= d[k]; end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
