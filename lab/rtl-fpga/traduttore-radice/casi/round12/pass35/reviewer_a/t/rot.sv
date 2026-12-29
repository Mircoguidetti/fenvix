module t #(parameter N=2048)(input clk, input [N:1] in, input [15:0] sh, output [N:1] o); genvar i; generate for(i=1;i<=N;i=i+1) begin:g assign o[i]=in[(sh+i)%N+1]; end endgenerate endmodule
