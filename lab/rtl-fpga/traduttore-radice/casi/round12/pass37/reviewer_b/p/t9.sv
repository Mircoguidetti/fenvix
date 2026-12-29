// adder tree, 16 bytes, levels in a 2-D array with generate
module t9(input clk,input [15:0][7:0] a,output logic [11:0] s); wire [11:0] n[5][16]; for(genvar i=0;i<16;i++) assign n[0][i]=12'(a[i]); for(genvar l=1;l<5;l++) for(genvar i=0;i<(16>>l);i++) assign n[l][i]=n[l-1][2*i]+n[l-1][2*i+1]; always_ff @(posedge clk) s<=n[4][0]; endmodule
