// a3 quiet and moving copies
module s(input clk, input a, input [3:0] c, output reg [3:0] y); always @(a) y = c; endmodule
module t(input clk, input a, input [3:0] c, output [3:0] y, z); wire w = a & !a; s u(clk, w, c, y); s v(clk, a, c, z); endmodule
