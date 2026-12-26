module sub #(parameter EN = 1)(input [3:0] a, output [3:0] y); if (~EN) assign y = a; else assign y = ~a; endmodule
module t_en4 #(parameter bit FAST = 1)(input clk, input [3:0] a, output [3:0] o); sub #(.EN(FAST)) u(a, o); endmodule
