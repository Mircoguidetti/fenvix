module t(input clk, input [2:0] n, input b, output reg [8:1] q); always @(posedge clk) q[n+3'd1]<=b; endmodule
