// j10 absolute value
module t(input clk, input signed [15:0] a, input [15:0] lim, output reg hit); wire [15:0] m = a[15] ? -a : a; always_ff @(posedge clk) hit <= m > lim; endmodule
