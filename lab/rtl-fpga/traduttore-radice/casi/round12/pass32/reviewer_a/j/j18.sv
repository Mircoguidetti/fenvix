// j18 sum of three
module t(input clk, input [15:0] x, y, z, w, output reg f); always_ff @(posedge clk) f <= x + y + z == w; endmodule
