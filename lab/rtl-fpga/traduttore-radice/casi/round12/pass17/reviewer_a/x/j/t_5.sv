module t_5(input clk, input [3:0] a, output logic [1:0] o); always_comb case (a) 4'b1x00: o = 1; 4'b0100: o = 2; default: o = 3; endcase endmodule
