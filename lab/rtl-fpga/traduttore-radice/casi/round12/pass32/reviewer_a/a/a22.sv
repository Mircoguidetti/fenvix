// a22 quiet with sel of index
module t(input clk, input a, input [3:0] i, input [15:0] c, output reg [15:0] y); wire w = a & !a; always @(w) y[i] = c[0]; endmodule
