// a27 quiet reads array whole
module t(input clk, input a, input [7:0] c [0:3], output reg [7:0] y [0:3]); wire w = a & !a; always @(w) y = c; endmodule
