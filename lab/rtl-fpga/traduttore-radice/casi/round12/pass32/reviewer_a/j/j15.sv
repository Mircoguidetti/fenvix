// j15 product
module t(input clk, input [7:0] a, b, output reg hit); always_ff @(posedge clk) hit <= a * b == 16'd3600; endmodule
