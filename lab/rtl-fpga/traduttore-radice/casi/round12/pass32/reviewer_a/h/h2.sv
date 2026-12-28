// h2 a second copy, that never moves
module s(input clk, input a, input [3:0] c, output reg [3:0] y); always @(a) y = c; endmodule
module t(input clk, input a, b, input [3:0] c, output [3:0] y, z); wire w = a & !a; s u(clk, w, c, y); logic [3:0] q; initial q = 4'd2; s v(clk, a ^ b, c, q); assign z = q; endmodule
