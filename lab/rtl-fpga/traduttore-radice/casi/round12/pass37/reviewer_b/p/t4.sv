// adder tree in one packed vector
module t4(input clk,input [7:0][7:0] a,output logic [10:0] s); wire [14:0][10:0] n; for(genvar i=0;i<8;i++) assign n[7+i]=11'(a[i]); for(genvar i=0;i<7;i++) assign n[i]=n[2*i+1]+n[2*i+2]; always_ff @(posedge clk) s<=n[0]; endmodule
