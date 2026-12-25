module t(input clk, input [3:0] a, input [1:0] b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat (a[0] ? b + 2'd1 : a[2:1]) y = y + 1; end endmodule
