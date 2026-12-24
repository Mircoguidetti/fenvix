module rombig(input clk, input [12:0] a, output reg [15:0] q); reg [15:0] m [0:8191]; integer i; initial for (i=0;i<8192;i=i+1) m[i] = i*7; always @(posedge clk) q <= m[a]; endmodule
