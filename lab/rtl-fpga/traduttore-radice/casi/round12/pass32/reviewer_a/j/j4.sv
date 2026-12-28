// j4 same width sum
module t(input clk, input [31:0] addr, input [31:0] len, input [31:0] top, output reg bad); always_ff @(posedge clk) bad <= addr + len > top; endmodule
