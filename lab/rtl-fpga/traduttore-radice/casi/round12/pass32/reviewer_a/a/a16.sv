// a16 quiet, value 0 at start
module t(input clk, input a, input [15:0] c, output reg [15:0] y); wire w = a & !a; always @(w) y = y + 1; endmodule
