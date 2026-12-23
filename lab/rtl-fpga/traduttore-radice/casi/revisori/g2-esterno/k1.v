module t(input clk, input a, input [3:0] x, output reg [3:0] y); always @* if (a) y = x; endmodule
