// 8-lane dot product: adder tree in one packed vector, and a counter with a compare
module t5(input clk,input rst,input signed [7:0][7:0] a,b,input v,input [15:0] x,y,output logic signed [18:0] s,output logic [15:0] c,output logic hit);
 wire signed [14:0][18:0] n; logic signed [7:0][15:0] p;
 always_ff @(posedge clk) for(int i=0;i<8;i++) p[i]<=$signed(a[i])*$signed(b[i]);
 for(genvar i=0;i<8;i++) assign n[7+i]=19'($signed(p[i])); for(genvar i=0;i<7;i++) assign n[i]=n[2*i+1]+n[2*i+2];
 always_ff @(posedge clk) begin s<=n[0]; if(rst) c<=0; else if(v) c<= x*y==32'h51 ? c+x : c+1; hit<=c==x+y; end
endmodule
