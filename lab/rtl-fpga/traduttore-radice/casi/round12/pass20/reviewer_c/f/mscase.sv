module t_mscase(input clk, input signed [3:0] a, output logic [3:0] o); always_comb case (a) -1: o = 1; 4'd8: o = 2; 4'sb0111: o = 3; 8'd1: o = 4; default: o = 0; endcase endmodule
