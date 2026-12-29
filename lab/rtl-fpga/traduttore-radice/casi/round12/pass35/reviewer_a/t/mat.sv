// 64 lanes, each one picks one of 32 words of a bus numbered from 1, at an offset of its own
module t #(parameter L=64, B=16)(input clk, input [0:1023] bus, input [15:0] base, output reg [L*B-1:0] q); genvar i,j; generate for(i=0;i<L;i=i+1) begin:g for(j=0;j<B;j=j+1) begin:h always @(posedge clk) q[i*B+j]<=bus[base+i*B+j]; end end endgenerate endmodule
