module gate #(parameter EN = 1)(input [3:0] a, output [3:0] y); assign y = a & {4{EN}}; endmodule
module t_e1 #(parameter logic EN = 1'b1)(input clk, input [3:0] a, output [3:0] o); gate #(.EN(EN)) u(a, o); endmodule
