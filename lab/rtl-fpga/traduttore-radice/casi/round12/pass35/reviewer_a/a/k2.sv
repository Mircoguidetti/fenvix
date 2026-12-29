module t(input clk, input [3:0] s, input b, output reg [16:1] q); genvar i; generate for(i=0;i<4;i=i+1) always @(posedge clk) if (s==i) q[s*4+i+1 -: 1]<=b; endgenerate endmodule
