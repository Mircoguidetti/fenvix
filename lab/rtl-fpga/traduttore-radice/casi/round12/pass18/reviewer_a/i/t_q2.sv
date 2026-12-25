module t_q2(input clk, input [1:0] a, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat (a ** 2) y = y + 1; end endmodule
