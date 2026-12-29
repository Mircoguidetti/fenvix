module t #(parameter N=8, W=4)(input clk, input [2:0] s, input [W-1:0] b, output reg [N*W:1] q); always @(posedge clk) q[s*W+W -: W]<=b; endmodule
