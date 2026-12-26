module sub #(parameter EN = 1)(input [3:0] a, output [3:0] y); assign y = a & {4{EN}}; endmodule
module t_en3(input clk, input [3:0] a, output [3:0] o); localparam int W = 8; sub #(.EN(W > 4)) u(a, o); endmodule
