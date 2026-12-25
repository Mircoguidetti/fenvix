module t_ca(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a) inside [-100:-1]: z = 1; b: z = 2; 8'h8?: z = 3; default: z = 0; endcase endmodule
