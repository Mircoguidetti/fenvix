// top=t
module t #(N=32)(input clk, rst, input [1:0] ev, input [1:0][6:0] s1, s2, input [3:0][6:0] wk, input [3:0] wv, output logic [1:0][N-1:0] gnt, output logic full);
 logic [N-1:0] v, r1, r2, req; logic [N-1:0][6:0] t1,t2; logic [N-1:0][N-1:0] age; logic [1:0][N-1:0] al;
 always_comb begin al='0; for (int p=0;p<2;p++) begin for (int i=0;i<N;i++) if (!v[i] && !(p==1&&al[0][i])) begin al[p]='0; al[p][i]=1; end end full = $countones(v)>N-2; end
 assign req=v&r1&r2;
 always_comb begin for (int i=0;i<N;i++) gnt[0][i]=req[i] && !(|(req & age[i])); for (int i=0;i<N;i++) gnt[1][i]=req[i]&&!gnt[0][i]&&!(|(req&~gnt[0]&age[i])); end
 for (genvar i=0;i<N;i++) begin always_ff @(posedge clk) if (rst) v[i]<=0; else if (|gnt[0]&&gnt[0][i]||gnt[1][i]) v[i]<=0; else if (!full&&(ev[0]&al[0][i]|ev[1]&al[1][i])) v[i]<=1;
  always_ff @(posedge clk) begin for (int p=0;p<2;p++) if (!full&&ev[p]&&al[p][i]) begin t1[i]<=s1[p]; t2[i]<=s2[p]; r1[i]<=0; r2[i]<=0; end for (int w=0;w<4;w++) if (v[i]&&wv[w]) begin if (t1[i]==wk[w]) r1[i]<=1; if (t2[i]==wk[w]) r2[i]<=1; end end
  for (genvar j=0;j<N;j++) if (i!=j) begin always_ff @(posedge clk) if (!full&&(ev[0]&al[0][i])) age[i][j]<=v[j]; else if (!full&&(ev[1]&al[1][i])) age[i][j]<=v[j]|(ev[0]&al[0][j]); else if (!v[j]) age[i][j]<=0; end else assign age[i][j]=0; end endmodule
