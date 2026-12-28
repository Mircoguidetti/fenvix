// j9 shifted compare
module t(input clk, input [31:0] a, input [31:0] b, output reg hit); always_ff @(posedge clk) hit <= (a << 2) == b; endmodule
