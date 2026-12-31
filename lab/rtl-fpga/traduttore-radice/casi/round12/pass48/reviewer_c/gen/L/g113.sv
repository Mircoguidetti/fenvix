module t #(parameter N = 16, W = 8, S = 2) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [S:0][N-1:0][W-1:0] st;
  always_ff @(posedge clk) begin st[0] <= d; for (int s = 0; s < S; s++) begin for (int k = 0; k < N; k++) if (c[s][k]) st[s+1][k] <= d[k];
    for (int k = 0; k < N/2; k++) begin if (en) st[s+1][32'(c[s][(k) % N]) * (N/2) + k][4:1] <= 4'(st[s][k] ^ W'(k)); end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
