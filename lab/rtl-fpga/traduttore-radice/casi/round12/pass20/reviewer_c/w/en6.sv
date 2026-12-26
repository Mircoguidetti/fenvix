module sub #(parameter EN = 1)(input [3:0] a, output [3:0] y); assign y = ~EN ? a : 4'd0; endmodule
module t_en6(input clk, input [3:0] a, output [3:0] o); sub #(.EN(1'b1)) u(a, o); endmodule
