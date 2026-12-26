// t - clk=2
module t(input clk, input [10:0] d, input [14:0] e, output reg [10:0] q, output reg [3:0] syn, output reg err); function [14:0] enc(input [10:0] x); integer i,j,k; begin enc=0; k=0; for(i=1;i<16;i=i+1) if((i&(i-1))!=0) begin enc[i-1]=x[k]; k=k+1; end for(j=0;j<4;j=j+1) for(i=1;i<16;i=i+1) if((i&(1<<j)) && i!=(1<<j)) enc[(1<<j)-1]=enc[(1<<j)-1]^enc[i-1]; end endfunction
 reg [14:0] c,f; reg [3:0] s; integer i,k; always @* begin c=enc(d)^e; s=0; for(i=1;i<16;i=i+1) if(c[i-1]) s=s^i[3:0]; f=c; if(s!=0) f[s-1]=~f[s-1]; end
 always @(posedge clk) begin k=0; for(i=1;i<16;i=i+1) if(i&(i-1)) begin q[k]<=f[i-1]; k=k+1; end syn<=s; err<=|s; end endmodule
