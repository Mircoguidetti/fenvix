module t_q1(input clk, input [1:0] a, b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat ((a + b) >> 1) y = y + 1; end endmodule
