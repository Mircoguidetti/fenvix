module t(input clk,input [1023:0] v,input [1023:0][7:0] d,output logic [1023:0][7:0] y,output logic [15:0] c); logic [1023:0][15:0] p;
always_comb begin p[0]=0; for(int i=1;i<1024;i++) p[i]=p[i-1]+v[i-1]; end always_ff @(posedge clk) begin c<=p[1023]; for(int i=0;i<1024;i++) if(v[i]) y[i]<=d[i]+p[i]; end endmodule
