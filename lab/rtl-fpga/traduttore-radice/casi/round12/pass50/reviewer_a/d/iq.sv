package p; parameter N=32, T=6; typedef struct packed {logic v; logic [1:0] rdy; logic [1:0][T-1:0] src; logic [T-1:0] dst; logic [31:0] pay;} e_t; endpackage
module t import p::*; (input clk, rst_n, flush, input [1:0] ev, input e_t [1:0] ei, output logic full, input [3:0] wv, input [3:0][T-1:0] wt, output logic [1:0] iv, output e_t [1:0] io, input [1:0] ir);
 e_t [N-1:0] q, n; logic [N-1:0][N-1:0] age, an; logic [N-1:0] rdy, fr; logic [1:0][$clog2(N)-1:0] fi, si; logic [1:0] fv;
 always_comb begin for (int i=0;i<N;i++) begin rdy[i] = q[i].v & (&q[i].rdy); fr[i]=~q[i].v; end
  fi='0; fv='0; for (int i=0;i<N;i++) if (fr[i] && !fv[0]) begin fi[0]=i[$clog2(N)-1:0]; fv[0]=1; end
  for (int i=N-1;i>=0;i--) if (fr[i] && !(fv[0] && fi[0]==i)) begin fi[1]=i[$clog2(N)-1:0]; fv[1]=1; end full = ~&fv;
  iv='0; si='0; for (int i=0;i<N;i++) if (rdy[i] && ((rdy & age[i])=='0)) begin iv[0]=1; si[0]=i; end
  for (int i=0;i<N;i++) if (rdy[i] && i!=si[0] && ((rdy & age[i] & ~(N'(1)<<si[0]))=='0)) begin iv[1]=iv[0]; si[1]=i; end
  for (int k=0;k<2;k++) io[k]=q[si[k]];
  n=q; an=age; for (int i=0;i<N;i++) for (int s=0;s<2;s++) for (int w=0;w<4;w++) if (wv[w] && wt[w]==q[i].src[s]) n[i].rdy[s]=1;
  for (int k=0;k<2;k++) if (iv[k]&ir[k]) n[si[k]].v=0;
  for (int k=0;k<2;k++) if (ev[k]&~full) begin n[fi[k]]=ei[k]; n[fi[k]].v=1; for (int s=0;s<2;s++) for (int w=0;w<4;w++) if (wv[w]&&wt[w]==ei[k].src[s]) n[fi[k]].rdy[s]=1;
   an[fi[k]] = ~fr; if (k==1 && ev[0]) an[fi[1]][fi[0]]=1; for (int i=0;i<N;i++) if (i!=fi[k] && !(k==1 && i==fi[0])) an[i][fi[k]]=0; end
  if (flush) for (int i=0;i<N;i++) n[i].v=0; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q<='0; age<='0; end else begin q<=n; age<=an; end
endmodule
