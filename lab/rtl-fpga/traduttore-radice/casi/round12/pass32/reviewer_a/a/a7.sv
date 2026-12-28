// a7 quiet with a case
module t(input clk, input a, input [1:0] i, input [3:0] c, output reg [3:0] y); wire w = a & !a; always @(w) case (i) 0: y = 1; 1: y = 5; 2: y = 9; default: y = 14; endcase endmodule
