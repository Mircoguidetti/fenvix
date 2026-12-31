module t #(parameter R=5,C=128,W=6)(input clk, input [2:0] r, rr, input [C-1:0] we, input [C-1:0][2:0] k, input [C-1:0] d, output logic [C-1:0][W-1:0] q);
 logic [R-1:0][C-1:0][W-1:0] v, n;
 always_comb begin n=v; for (int i=0;i<C;i++) if (we[i]) begin n[r][i][k[i]] = d[i]; if (n[r][i][0]) n[r][i][1] = d[i]; end end
 always_ff @(posedge clk) v<=n; assign q = v[rr];
endmodule
