// adder tree of a multiply-accumulate unit made of instances, results on one packed bus
module add2 #(W=16)(input [W-1:0] a,b,output [W-1:0] y); assign y=a+b; endmodule
module t10(input clk,input [3:0][7:0] a,output [15:0] s); wire [6:0][15:0] n; for(genvar i=0;i<4;i++) assign n[3+i]={8'b0,a[i]}; for(genvar i=0;i<3;i++) add2 u(n[2*i+1],n[2*i+2],n[i]); assign s=n[0]; endmodule
