module t(input [0:31] v, input [2:0] s, output [3:0] y); genvar i; generate for(i=0;i<4;i=i+1) begin:g assign y[i]=v[s+s*2+i]; end endgenerate endmodule
