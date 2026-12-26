module sub #(parameter EN = 1)(input [3:0] a, output [3:0] y); assign y = {a[1:0], EN, a[2]}; endmodule
module t_en5 #(parameter EN = 1'b1)(input clk, input [3:0] a, output [3:0] o); sub #(.EN(EN)) u(a, o); endmodule
