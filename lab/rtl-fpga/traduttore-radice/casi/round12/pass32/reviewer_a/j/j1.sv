// j1 a sum of an address and a shorter length
module t(input clk, input [31:0] addr, input [7:0] len, input [31:0] top, output reg bad); always_ff @(posedge clk) bad <= addr + len > top; endmodule
