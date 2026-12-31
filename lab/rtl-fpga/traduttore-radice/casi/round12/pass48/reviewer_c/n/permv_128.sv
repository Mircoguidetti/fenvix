module t #(parameter N = 128, W = 16, S = 2) (input logic clk, input logic [S-1:0][N-1:0][$clog2(N)-1:0] ix, input logic [S-1:0][N-1:0] v, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  logic [S:0][N-1:0][W-1:0] r;
  always_ff @(posedge clk) begin r[0] <= d; for (int s = 0; s < S; s++) for (int i = 0; i < N; i++) if (v[s][i]) r[s+1][ix[s][i]] <= r[s][i]; end
  assign q = r[S];
endmodule
