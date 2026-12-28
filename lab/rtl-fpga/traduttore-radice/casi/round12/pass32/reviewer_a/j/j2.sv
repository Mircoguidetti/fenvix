// j2 the same against a number
module t(input clk, input [31:0] addr, input [7:0] len, output reg bad); always_ff @(posedge clk) bad <= addr + len > 32'h2000_0000; endmodule
