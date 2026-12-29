module t(input clk, input [3:0] n, input b, output reg [16:1] q); always @(posedge clk) q[n]<=b; endmodule
