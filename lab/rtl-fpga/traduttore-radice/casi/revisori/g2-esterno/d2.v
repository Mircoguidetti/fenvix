module t(input clk, input [2:0] i, input [5:0] x, output reg [3:0] q); always @(posedge clk) q <= x[i -: 4]; endmodule
