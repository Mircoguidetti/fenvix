module t(input clk, input [3:0] a, output reg [3:0] y [2][3]); always @(posedge clk) begin y<='{default:'0}; y[a[0]][a[2:1]]<=a; end endmodule
