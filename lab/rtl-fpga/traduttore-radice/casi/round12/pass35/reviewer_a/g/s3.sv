module t(input [31:2] v, input [1:0] s, output [7:0] y); genvar i; generate for(i=3;i>=0;i=i-1) begin:g assign y[i*2+:2]=v[s*i+:2]; end endgenerate endmodule
