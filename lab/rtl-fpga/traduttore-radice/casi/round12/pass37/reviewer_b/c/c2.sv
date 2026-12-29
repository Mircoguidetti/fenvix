// packed scoreboard with bit writes of a vector and later reads in the same process
module c2(input clk,input rst,input [15:0] s,input [3:0] a,b,input v,output logic [15:0] m,output logic [15:0] n,output logic [4:0] cnt,output logic f);
 always_comb begin n=m; for(int i=0;i<16;i++) n[i]=m[i]^s[i]; if(v) begin n[a]=1; n[b]=n[a]&~n[15]; end for(int i=15;i>0;i-=2) n[i]=n[i-1]|n[i]; f=n[3]; n[7:4]={n[4],n[5],n[6],n[7]}; cnt=0; foreach(n[i]) cnt+=5'(n[i]); end
 always_ff @(posedge clk) if(rst) m<='1; else begin for(int i=0;i<8;i++) m[2*i]<=n[2*i]; for(int i=7;i>=0;i--) m[2*i+1]<=n[2*i]^n[2*i+1]; if(v) m[a]<=0; m[0]<=m[1]; end
endmodule
