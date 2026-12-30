module t(input clk,en,input [31:0][7:0] a,input [7:0] w,output logic [31:0][7:0] y,input [7:0] r); logic [31:0][31:0][7:0] t;
always_ff @(posedge clk) for(int i=0;i<32;i++) for(int j=0;j<32;j++) if(en&&w==i) t[j][i]<=a[j]; always_comb y=t[r%32]; endmodule
