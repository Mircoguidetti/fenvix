module t_f(input clk, input [3:0] a, input [3:0] m [4], output logic [1:0] o); always_comb case (1'b1) a inside {m}: o = 1; default: o = 2; endcase endmodule
