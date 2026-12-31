module t #(parameter N = 8, W = 16, S = 2) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [W-1:0] st [S+1][N];
  always_ff @(posedge clk) if (en) begin for (int k = 0; k < N; k++) st[0][k] <= d[k]; for (int s = 0; s < S; s++) begin for (int k = 0; k < N; k++) st[s+1][k][W-1] <= '0;
    for (int k = 0; k < N/2; k++) begin st[s+1][2*k + 32'(^st[s][k + N/2])][8:1] <= 8'(st[s][k + N/2] + d[k]); end
    for (int k = 0; k < N/2; k++) begin st[s+1][32'(st[s][2*k + 1][s+1]) * (N/2) + k] <= d[2*k]; end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
