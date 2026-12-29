// 64-lane permute 64x8 with index vector, compress/expand (prefix popcount), 4096 bit
module vlsu #(N=64)(input clk,input [N-1:0][7:0] a,input [N-1:0][5:0] ix,input [N-1:0] m,output logic [N-1:0][7:0] p,c,e,output logic [6:0] n);
 logic [N-1:0][7:0] cc,ee; logic [6:0] k; always_comb begin k=0; cc='0; ee='0; for(int i=0;i<N;i++) if(m[i]) begin cc[k[5:0]]=a[i]; ee[i]=a[k[5:0]]; k=k+1; end end
 always_ff @(posedge clk) begin for(int i=0;i<N;i++) p[i]<=a[ix[i]]; c<=cc; e<=ee; n<=k; end
endmodule
