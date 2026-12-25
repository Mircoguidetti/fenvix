module sb #(parameter logic [3:0] M = 0)(input [3:0] a, output [1:0] o); assign o = a == M ? 1 : 2; endmodule
module t_j(input clk, input [3:0] a, output logic [1:0] o); sb #(.M(4'b1x00)) u(a, o); endmodule
