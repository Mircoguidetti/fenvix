module t #(parameter N = 8, W = 16, S = 2) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [W-1:0] st [S+1][N];
  always_comb begin for (int k = 0; k < N; k++) st[0][k] = d[k]; for (int s = 0; s < S; s++) begin for (int k = 0; k < N; k++) st[s+1][k] = d[k];
    for (int k = 0; k < N/2; k++) begin if (en) st[s+1][(k + 32'(c[s][(k) % N]) * 3) % N][8:1] = 8'(st[s+1][k] + d[k]); end
    for (int k = 0; k < N/2; k++) begin if (en) st[s+1][k + (^st[s][k + N/2] ? N/2 : 0)] = d[2*k]; end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
