// t - clk=2
module t(input clk,input [63:0][63:0] a,output logic [63:0][63:0] b); always_ff @(posedge clk) for(int i=0;i<64;i++) for(int j=0;j<64;j++) b[j][i]<=a[i][j]; endmodule