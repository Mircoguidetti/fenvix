module t #(parameter N = 64, W = 16, S = 3) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [N-1:0][W-1:0] st [S+1];
  always_ff @(posedge clk) if (en) begin st[0] <= d; for (int s = 0; s < S; s++) begin st[s+1] <= st[s];
    for (int k = 0; k < N/2; k++) begin if (v[k]) st[s+1][(k + 32'(c[s][(2*k) % N]) * 3) % N][8:1] <= 8'(st[s][2*k] ^ W'(k)); else st[s+1][k] <= d[k]; end
    for (int k = 0; k < N/2; k++) begin if (en) st[s+1][32'((st[s][k + N/2] > d[k + N/2])) * (N/2) + k] <= st[s][k + N/2] + d[k]; end
    for (int k = 0; k < N/2; k++) begin st[s+1][2*k + 32'(c[s][(2*k) % N])][8:1] <= 8'(st[s][2*k]); end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
