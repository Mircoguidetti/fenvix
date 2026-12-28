// a23 quiet with +=
module t(input clk, input a, input [3:0] i, input [15:0] c, output reg [15:0] y); wire w = a & !a; initial y = 3; always @(w) y += c; endmodule
