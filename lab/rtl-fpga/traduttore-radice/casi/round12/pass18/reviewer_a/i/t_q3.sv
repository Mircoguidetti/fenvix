module t_q3(input clk, input [3:0] a, b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat ((a + b) >> 2) y = y + 1; end endmodule
