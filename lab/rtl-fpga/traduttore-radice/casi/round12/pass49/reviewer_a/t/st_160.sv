module t #(parameter N=16, W=8, S=160) (input clk, input [N-1:0][W-1:0] d, input [S-1:0][N/2-1:0] c, output logic [N-1:0][W-1:0] q);
 logic [N-1:0][W-1:0] st [S+1]; assign st[0] = d;
 for (genvar s=0;s<S;s++) begin : G logic [W-1:0] n [N];
  always_comb for (int k=0;k<N/2;k++) begin n[2*k] = c[s][k] ? st[s][k+N/2] : st[s][k]; n[2*k+1] = c[s][k] ? st[s][k] : st[s][k+N/2]; if (n[2*k] > n[2*k+1]) n[2*k] = st[s][k]; end
  for (genvar k=0;k<N;k++) assign st[s+1][k] = n[k]; end
 always_ff @(posedge clk) q <= st[S]; endmodule
