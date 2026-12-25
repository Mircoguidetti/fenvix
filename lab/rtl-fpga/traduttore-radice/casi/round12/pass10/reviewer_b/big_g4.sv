module g4 #(parameter N=128)(input clk, rst, input [3:0] al, input [3:0] fr, input [3:0][6:0] ft, output logic [3:0][6:0] t, output logic [3:0] ok); // free list
 logic [N-1:0] f, n; always_comb begin n=f; t='0; ok='0; for (int p=0;p<4;p++) if (al[p]) begin for (int i=0;i<N;i++) if (n[i]) begin t[p]=7'(i); ok[p]=1; n[i]=0; break; end end for (int p=0;p<4;p++) if (fr[p]) n[ft[p]]=1; end
 always_ff @(posedge clk or posedge rst) if (rst) f<='1; else f<=n; endmodule
