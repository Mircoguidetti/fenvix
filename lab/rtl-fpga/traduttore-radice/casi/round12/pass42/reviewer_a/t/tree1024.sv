module t(input clk,input [1023:0][15:0] a,input [1023:0] m,output logic [31:0] y); logic [2046:0][31:0] t;
always_comb begin for(int i=0;i<1024;i++) t[1023+i]=m[i]?32'(signed'(a[i])):0; for(int i=1022;i>=0;i--) t[i]=t[2*i+1]+t[2*i+2]; end always_ff @(posedge clk) y<=t[0]; endmodule
