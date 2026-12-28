module g5 #(parameter N=4)(input clk, input [N-1:0] d, output [N-1:0] q);  genvar i; generate for(i=0;i<N;i++) begin: b assign q[i]= (i==N-1) ? d[i] : d[i+1]^d[i]; end endgenerate endmodule
