//TOP t
module t #(parameter N=8, W=4, S=3) (input clk, input [N-1:0][W-1:0] d, input [S-1:0][N/2-1:0] c, output logic [N-1:0][W-1:0] q);
 logic [N-1:0][W-1:0] st [S+1];
 assign st[0] = d;
 for (genvar s = 0; s < S; s++) begin : G
  always_comb for (int k = 0; k < N/2; k++) begin st[s+1][2*k] = c[s][k] ? st[s][k+N/2] : st[s][k]; st[s+1][2*k+1] = c[s][k] ? st[s][k] : st[s][k+N/2]; end
 end
 always_ff @(posedge clk) q <= st[S];
endmodule
