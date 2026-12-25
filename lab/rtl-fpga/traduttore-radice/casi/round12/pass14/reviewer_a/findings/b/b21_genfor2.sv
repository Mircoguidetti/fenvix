module t(input clk, input [7:0] a[4], output logic [9:0] s); logic [9:0] p[5]; assign p[0]=0; for(genvar i=0;i<4;i++) assign p[i+1]=p[i]+a[i]; always_ff @(posedge clk) s<=p[4]; endmodule
