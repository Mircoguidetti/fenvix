module t #(parameter N = 8, W = 11, S = 3) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [N-1:0][W-1:0] st [S+1];
  always_comb begin st[0] = d; for (int s = 0; s < S; s++) begin st[s+1] = st[s];
    for (int k = 0; k < N/2; k++) begin if (v[k]) st[s+1][(2*k) ^ 32'((st[s][k] > d[k]))][5:1] = 5'(st[s][k]); else st[s+1][2*k] = d[k]; end
    for (int k = 0; k < N/2; k++) begin st[s+1][(k + 32'(c[s][(2*k + 1) % N]) * 3) % N] = st[s+1][k] + d[k]; end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
