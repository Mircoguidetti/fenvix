module t #(parameter N=128,W=64,R=12,P=8)(input clk, rst_n, input [P-1:0] we, input [P-1:0][6:0] wa, input [P-1:0][W-1:0] wd, input [R-1:0][6:0] ra, output logic [R-1:0][W-1:0] rd);
 logic [N-1:0][W-1:0] q; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q<='0; else for (int p=0;p<P;p++) if (we[p] && wa[p]!=0) q[wa[p]]<=wd[p];
 always_comb for (int r=0;r<R;r++) begin rd[r]=q[ra[r]]; for (int p=0;p<P;p++) if (we[p] && wa[p]==ra[r] && wa[p]!=0) rd[r]=wd[p]; end endmodule
