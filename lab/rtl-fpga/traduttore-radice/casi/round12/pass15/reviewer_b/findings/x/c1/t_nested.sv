module t_nested(input clk, input [7:0] a, output logic [7:0] y); module inn(input [7:0] x, output [7:0] z); assign z = x + 1; endmodule inn u(a, y); endmodule
