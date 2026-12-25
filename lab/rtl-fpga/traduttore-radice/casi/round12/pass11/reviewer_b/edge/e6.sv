// top=t clocks=clk=2
module t #(parameter N=4)(input clk, rst, input [N-1:0] push, pop, input [N-1:0][15:0] d, output logic [N-1:0][15:0] q, output logic [N-1:0] e, f);
 // linked list multi-queue
 logic [15:0] mem [16]; logic [3:0] nxt [16]; logic [N-1:0][3:0] hd, tl; logic [N-1:0][4:0] cn; logic [15:0] fr; logic [3:0] fi; logic [1:0] ws, rs; logic wv, rv;
 always_comb begin fi='0; for (int i=15;i>=0;i--) if (fr[i]) fi=4'(i); wv=0; ws=0; rv=0; rs=0; for (int i=0;i<N;i++) begin if (push[i]&&!wv&&|fr) begin wv=1; ws=2'(i); end if (pop[i]&&!rv&&cn[i]!=0) begin rv=1; rs=2'(i); end e[i]=cn[i]==0; f[i]=cn[i]>=8; q[i]=mem[hd[i]]; end end
 always_ff @(posedge clk) if (rst) begin fr<='1; hd<='0; tl<='0; cn<='0; end else begin if (wv) begin mem[fi]<=d[ws]; fr[fi]<=0; if (cn[ws]==0||(rv&&rs==ws&&cn[ws]==1)) hd[ws]<=fi; else nxt[tl[ws]]<=fi; tl[ws]<=fi; end if (rv) begin fr[hd[rs]]<=1; if (cn[rs]!=1) hd[rs]<=nxt[hd[rs]]; end for (int i=0;i<N;i++) cn[i]<=cn[i]+5'(wv&&ws==i)-5'(rv&&rs==i); end
endmodule
