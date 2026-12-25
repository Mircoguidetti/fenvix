module t_q7(input clk, input [2:0] a, output reg [7:0] y); integer i; always @(posedge clk) begin y = 0; repeat ((a + 3'd1) ? 2 : 3) y = y + 1; end endmodule
