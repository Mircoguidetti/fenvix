module t_g(input clk, input [3:0] a, input [3:0] m [4], output logic [1:0] o); always_comb case (a) inside 4'd1, [4'd5:4'd7]: o = 1; 4'b1??0: o = 3; default: o = 2; endcase endmodule
