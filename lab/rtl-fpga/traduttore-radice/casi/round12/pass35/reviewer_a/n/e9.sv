module t(input clk, input [7:0] d, input [2:0] i, output reg [63:0] q); integer k; always @(posedge clk) for (k=0;k<8;k=k+1) q[(k+i)%8*8 +: 8] <= d+k; endmodule
