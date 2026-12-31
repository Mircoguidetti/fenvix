// stages kept as rows of an array: each lane reads one of two lanes of the row before (FFT / Benes, read form)
module t #(parameter N = 128, W = 16, S = $clog2(N)) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [S-1:0][N-1:0] c, output logic [N-1:0][W-1:0] q);
  logic [N-1:0][W-1:0] st [S+1];
  always_comb begin st[0] = d; for (int s = 0; s < S; s++) for (int k = 0; k < N; k++) st[s+1][k] = st[s][c[s][k] ? k ^ (1 << s) : k]; end
  always_ff @(posedge clk) q <= st[S];
endmodule
