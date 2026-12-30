module b3 #(parameter N=32)(input clk, rst, input [3:0] a, r, input [3:0][$clog2(N)-1:0] ri, output logic [3:0][$clog2(N)-1:0] g, output logic [3:0] gv);
 logic [N-1:0] f, n;
 always_comb begin n=f; g='0; gv='0; for (int p=0;p<4;p++) if (a[p]) for (int i=0;i<N;i++) if (n[i]) begin g[p]=$clog2(N)'(i); gv[p]=1; n[i]=0; break; end for (int p=0;p<4;p++) if (r[p]) n[ri[p]]=1; end
 always_ff @(posedge clk) if (rst) f<='1; else f<=n;
endmodule
