//TOP t
// Benes/omega network 64 lanes, 512+ bits, stages in packed row array, comb + pipeline
module t #(parameter N=64, W=16, S=6) (input clk, input [N-1:0][W-1:0] d, input [S-1:0][N/2-1:0] c, output logic [N-1:0][W-1:0] q);
 logic [N-1:0][W-1:0] st [S+1]; always_comb st[0] = d;
 for (genvar s=0;s<S;s++) begin : G logic [N-1:0][W-1:0] n; always_comb for (int k=0;k<N/2;k++) begin n[2*k] = c[s][k] ? st[s][k+N/2] : st[s][k]; n[2*k+1] = c[s][k] ? st[s][k] : st[s][k+N/2]; end
  if (s % 2) always_ff @(posedge clk) st[s+1] <= n; else assign st[s+1] = n; end
 always_ff @(posedge clk) q <= st[S]; endmodule
