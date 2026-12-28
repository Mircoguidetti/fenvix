// a4 quiet nonblocking
module t(input clk, input a, input [3:0] c, output reg [3:0] y); wire w = a & !a; always @(w) y <= c; endmodule
