module t #(parameter N = 8, W = 24, S = 3) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [S:0][N-1:0][W-1:0] st;
  always_comb begin st[0] = d; for (int s = 0; s < S; s++) begin st[s+1] = '0;
    for (int k = 0; k < N/2; k++) begin if (v[k]) st[s+1][(k + 32'(^st[s][2*k + 1]) * 3) % N] = st[s+1][k] + d[k]; else st[s+1][2*k] = d[k]; end
    for (int k = 0; k < N/2; k++) begin if ((st[s][k + N/2] > d[k + N/2])) st[s+1][k + ((st[s][k + N/2] > d[k + N/2]) ? N/2 : 0)] = st[s][k + N/2]; end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
