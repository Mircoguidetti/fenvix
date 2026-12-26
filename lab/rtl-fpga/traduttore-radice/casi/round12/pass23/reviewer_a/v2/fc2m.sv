//# fc2m
module t(input clk, input [7:0] a, output reg [7:0] o); always @* begin o = 9; if (a[0]) o = 1; end endmodule
