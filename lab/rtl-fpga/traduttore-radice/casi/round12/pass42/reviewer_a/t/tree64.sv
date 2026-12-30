module t(input clk,input [63:0][15:0] a,input [63:0] m,output logic [31:0] y); logic [126:0][31:0] t;
always_comb begin for(int i=0;i<64;i++) t[63+i]=m[i]?32'(signed'(a[i])):0; for(int i=62;i>=0;i--) t[i]=t[2*i+1]+t[2*i+2]; end always_ff @(posedge clk) y<=t[0]; endmodule
