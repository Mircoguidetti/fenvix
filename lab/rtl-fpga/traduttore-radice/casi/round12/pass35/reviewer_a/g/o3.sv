module t(input [32:1] v, input [2:0] s, output [3:0] y); genvar i; generate for(i=1;i<4;i=i+1) begin:g assign y[i]=v[s*i+s+1]; end endgenerate assign y[0]=0; endmodule
