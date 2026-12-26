module t_ucase(input clk, input [1:0] a, output logic [1:0] o); always_comb unique case (a) 0: o = 1; 1: o = 2; 2: o = 3; endcase endmodule
