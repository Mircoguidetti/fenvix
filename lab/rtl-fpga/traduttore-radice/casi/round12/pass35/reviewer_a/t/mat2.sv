// 32 lanes of 32 bits: each one takes a word of a bus numbered from the left, at row + column
module t #(parameter L=32, B=32)(input clk, input [0:1023] bus, input [9:0] row, input [3:0] col, output reg [L*B-1:0] q); genvar i,j; generate for(i=0;i<L;i=i+1) begin:g for(j=0;j<B;j=j+1) begin:h always @(posedge clk) q[i*B+j]<=bus[(row+col*32+i*B+j)%1024]; end end endgenerate endmodule
