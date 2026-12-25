module t_nb(input clk, input signed [7:0] a, output logic z); always_comb case (a) 8'hf0: z = 1; 0: z = 1; default: z = 0; endcase endmodule
