module t(input clk, input [2:0] n, output reg [8:1] v); always @(posedge clk) begin v <= 0; v[~n] <= 1; end endmodule
