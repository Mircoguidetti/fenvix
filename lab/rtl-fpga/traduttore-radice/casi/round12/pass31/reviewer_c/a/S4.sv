module t(input clk, input c, input [2:0] n, input [3:0] i, output reg [7:0] q); always @(posedge clk) begin if ($signed({c, n}) < 0) q[i] <= ~q[i]; end endmodule
