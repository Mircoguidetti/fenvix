// j11 max of two
module t(input clk, input [15:0] a, b, c, output reg hit); wire [15:0] m = a > b ? a : b; always_ff @(posedge clk) hit <= m == c; endmodule
