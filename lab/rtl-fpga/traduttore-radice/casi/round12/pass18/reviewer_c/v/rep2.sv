module t(input clk, input signed [3:0] a, input [1:0] b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat (a) y = y + 1; end endmodule
