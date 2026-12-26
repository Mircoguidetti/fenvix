// t - clk=2
module t #(parameter int M=4,S=3,W=8)(input clk,rst_n,input [M-1:0] v,input [M-1:0][1:0] dst,input [M-1:0][W-1:0] d,output logic [M-1:0] r,output logic [S-1:0] ov,output logic [S-1:0][W-1:0] o,input [S-1:0] ord);
 logic [S-1:0][M-1:0] rq,gn; logic [S-1:0][$clog2(M)-1:0] pt; for(genvar s=0;s<S;s++) begin:g for(genvar m=0;m<M;m++) assign rq[s][m]=v[m]&&dst[m]==s; always_comb begin gn[s]='0; for(int k=0;k<M;k++) begin automatic int j=(int'(pt[s])+k)%M; if(rq[s][j]) begin gn[s][j]=1'b1; break; end end end
 always_ff @(posedge clk,negedge rst_n) if(!rst_n) begin pt[s]<='0; ov[s]<='0; o[s]<='0; end else if(!ov[s]||ord[s]) begin ov[s]<=|gn[s]; for(int m=0;m<M;m++) if(gn[s][m]) begin o[s]<=d[m]; pt[s]<=(m==M-1)?'0:$clog2(M)'(m+1); end end end
 always_comb for(int m=0;m<M;m++) begin r[m]=0; for(int s=0;s<S;s++) r[m]|=gn[s][m]&(!ov[s]|ord[s]); end endmodule
