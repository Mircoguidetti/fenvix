module xb16 #(N=16,W=32)(input clk,input [N-1:0][3:0] s,input [N-1:0] v,input [N-1:0][W-1:0] d,output logic [N-1:0][W-1:0] q,output logic [N-1:0] g,output logic [N-1:0] rdy);
 logic [N-1:0][N-1:0] rq,gt; logic [3:0] pt[N];
 always_comb begin for(int o=0;o<N;o++) for(int i=0;i<N;i++) rq[o][i]=v[i]&&s[i]==o; rdy='0; for(int o=0;o<N;o++) begin gt[o]='0; for(int k=0;k<N;k++) begin automatic logic [3:0] x=pt[o]+4'(k); if(rq[o][x]&&gt[o]=='0) gt[o][x]=1; end for(int i=0;i<N;i++) rdy[i]|=gt[o][i]; end end
 always_ff @(posedge clk) for(int o=0;o<N;o++) begin g[o]<=|gt[o]; for(int i=0;i<N;i++) if(gt[o][i]) begin q[o]<=d[i]; pt[o]<=4'(i+1); end end
endmodule
