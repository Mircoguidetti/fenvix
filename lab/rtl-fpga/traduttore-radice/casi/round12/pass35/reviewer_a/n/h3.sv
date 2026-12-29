module t(input [7:0] v, input [2:0] s, output [3:0] y); wire [8:1] d=v; genvar i; generate for (i=3;i>=0;i=i-1) begin:g assign y[i]=d[3'(i)*s]; end endgenerate endmodule
