module t #(parameter N=8, W=4)(input clk, input [2:0] s, input [W-1:0] b, output reg [W-1:0] q); reg [W-1:0] m [N:1]; always @(posedge clk) begin m[s+1]<=b; q<=m[N-s]; end endmodule
