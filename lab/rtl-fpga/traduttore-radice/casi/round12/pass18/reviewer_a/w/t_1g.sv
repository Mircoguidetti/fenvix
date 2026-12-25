module t_1g(input clk, input signed [7:0] a, output logic z); always_comb case (int'(a)) inside [-10:-1]: z = 1; 8'd20: z = 1; default: z = 0; endcase endmodule
