module t(input clk,en,input [15:0][15:0][7:0] a,output logic [15:0][15:0][7:0] y); logic [15:0][15:0][7:0] t;
always_comb for(int i=0;i<16;i++) for(int j=0;j<16;j++) if(en) t[j][i]=a[i][j]; else t[j][i]=a[j][i]; always_ff @(posedge clk) y<=t; endmodule
