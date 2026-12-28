// a10 quiet with a loop
module t(input clk, input a, input [1:0] i, input [15:0] c, output reg [15:0] y); wire w = a & !a; always @(w) for (int k = 0; k < 16; k++) y[k] = c[15-k]; endmodule
