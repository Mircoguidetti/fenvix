module t(input clk, input signed [3:0] n, input [2:0] d, output reg [7:-8] q); always @(posedge clk) q[int'(n)+:3]<=d; endmodule
