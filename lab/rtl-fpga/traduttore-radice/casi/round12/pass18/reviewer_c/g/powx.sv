module t(input clk, input [1:0] a, b, input [3:0] c, output [15:0] x, y, z); assign x = 2 ** (a+b); assign y = c ** (a+b); assign z = (a+b) ** 2; endmodule
