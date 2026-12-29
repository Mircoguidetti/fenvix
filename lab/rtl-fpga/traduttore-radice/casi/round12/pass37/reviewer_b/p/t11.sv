// fixed priority over 32 requests, written as a chain, and a counter next to it
module t11(input clk,input rst,input [31:0] r,input v,input [15:0] x,y,output [31:0] g,output any,output logic [15:0] c,output logic hit);
 wire [32:0] k; assign k[0]=0; for(genvar i=0;i<32;i++) begin assign g[i]=r[i]&~k[i]; assign k[i+1]=k[i]|r[i]; end assign any=k[32];
 always_ff @(posedge clk) begin if(rst) c<=0; else if(v) c<= x*y==32'h51 ? c+x : c+1; hit<=c==x+y; end
endmodule
