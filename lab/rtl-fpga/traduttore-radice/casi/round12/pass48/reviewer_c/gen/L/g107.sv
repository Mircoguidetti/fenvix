module t #(parameter N = 24, W = 11, S = 3) (input logic clk, rst, en, input logic [N-1:0] v, input logic [S-1:0][N-1:0] c, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, o, input logic [1:0] y);
  logic [N-1:0][W-1:0] st [S+1];
  always_ff @(posedge clk) begin st[0] <= d; for (int s = 0; s < S; s++) begin st[s+1] <= '0;
    for (int k = 0; k < N/2; k++) begin if (c[s][(2*k) % N]) st[s+1][(N - 1 - k) - 32'((st[s][2*k] > d[2*k]))] <= st[s][2*k] ^ W'(k); end
    for (int k = 0; k < N/2; k++) begin if (en) st[s+1][2*k + 1 - 32'(st[s][2*k][0])][5:1] <= 5'(st[s][2*k]); end end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin q[i] <= st[S][i]; o[i] <= y <= S ? st[y][i] : '0; end
endmodule
