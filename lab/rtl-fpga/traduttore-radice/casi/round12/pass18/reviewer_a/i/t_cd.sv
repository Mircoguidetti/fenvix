module t_cd(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a) inside [-100:-1]: z = 1; b[3:0]: z = 2; default: z = 0; endcase endmodule
