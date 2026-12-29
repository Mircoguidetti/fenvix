module t #(parameter int K=8)(input clk, input signed [3:0] n, input [18:0] v, output reg [3:0] q); always @(posedge clk) q<=v[n+K+:4]; endmodule
