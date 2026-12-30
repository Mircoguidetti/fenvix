module t(input clk,input [63:0] v,input [63:0][7:0] d,output logic [63:0][7:0] y,output logic [15:0] c); logic [63:0][15:0] p;
always_comb begin p[0]=0; for(int i=1;i<64;i++) p[i]=p[i-1]+v[i-1]; end always_ff @(posedge clk) begin c<=p[63]; for(int i=0;i<64;i++) if(v[i]) y[i]<=d[i]+p[i]; end endmodule
