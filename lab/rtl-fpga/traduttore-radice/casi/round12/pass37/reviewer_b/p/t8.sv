// priority chain
module t8 #(N=32)(input clk,input [N-1:0] r,output [N-1:0] g,output any); wire [N:0] c; assign c[0]=0; for(genvar i=0;i<N;i++) begin assign g[i]=r[i]&~c[i]; assign c[i+1]=c[i]|r[i]; end assign any=c[N]; endmodule
