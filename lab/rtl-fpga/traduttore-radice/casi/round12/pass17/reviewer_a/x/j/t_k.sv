module sb #(parameter logic [3:0] M = 0)(input [3:0] a, output [1:0] o); assign o = a == M ? 1 : 2; endmodule
module t_k(input clk, input [3:0] a, output logic [1:0] o); always_comb o = {a, 1'b0} == {4'b1x00, 1'b0} ? 1 : 2; endmodule
