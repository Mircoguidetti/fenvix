// double buffer with one process for each lane: the half of the row is chosen by a bit of its own
module t #(parameter N = 8, W = 16) (input logic clk, rst_n, input logic [N-1:0] h, we, input logic [N-1:0][W-1:0] d, input logic a, input logic ra, output logic [1:0][N-1:0][W-1:0] q);
  logic [N-1:0][1:0][W-1:0] m [2];
  for (genvar i = 0; i < N; i++) begin : g always_ff @(posedge clk) if (we[i]) m[a][i][h[i]] <= d[i]; assign q[0][i] = m[ra][i][0], q[1][i] = m[ra][i][1]; end
endmodule
