module t(input clk, input [2:0] n, output reg [3:-4] v); always @(posedge clk) begin v <= 0; v[n +: 1] <= 1; end endmodule
