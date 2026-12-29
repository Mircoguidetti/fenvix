module t(input [7:0] v, input [2:0] s, r, output [3:0] y); wire [8:1] d=v; genvar i; generate for (i=0;i<4;i=i+1) begin:g assign y[i]=d[(s&3'(i))+(r&3'(i))+(s&3'(i))]; end endgenerate endmodule
