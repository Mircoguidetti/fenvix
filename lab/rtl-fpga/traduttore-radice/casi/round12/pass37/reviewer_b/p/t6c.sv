module t6c(input clk,input rst,input [7:0][7:0] a,input v,input [15:0] x,y,output logic [10:0] s,output logic [15:0] c,output logic hit);
 always_ff @(posedge clk) begin s<=11'(a[0])+a[1]+a[2]+a[3]+a[4]+a[5]+a[6]+a[7]; if(rst) c<=0; else if(v) c<= x*y==32'h51 ? c+x : c+1; hit<=c==x+y; end
endmodule
