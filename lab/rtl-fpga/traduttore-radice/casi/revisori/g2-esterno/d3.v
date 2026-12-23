// divisione per zero
module t(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q, r); always @(posedge clk) begin q <= a / b; r <= a % b; end endmodule
