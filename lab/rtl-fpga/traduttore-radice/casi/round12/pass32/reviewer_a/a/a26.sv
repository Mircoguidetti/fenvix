// a26 quiet with wide data
module t(input clk, input a, input [199:0] c, output reg [199:0] y); wire w = a & !a; always @(w) y = {c[99:0], c[199:100]}; endmodule
