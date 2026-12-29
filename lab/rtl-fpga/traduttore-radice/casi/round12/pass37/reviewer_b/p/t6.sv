module t6(input clk,input rst,input [7:0][7:0] a,input v,input [15:0] x,y,output logic [10:0] s,output logic [15:0] c,output logic hit);
 wire [14:0][10:0] n; for(genvar i=0;i<8;i++) assign n[7+i]=11'(a[i]); for(genvar i=0;i<7;i++) assign n[i]=n[2*i+1]+n[2*i+2];
 always_ff @(posedge clk) begin s<=n[0]; if(rst) c<=0; else if(v) c<= x*y==32'h51 ? c+x : c+1; hit<=c==x+y; end
endmodule
