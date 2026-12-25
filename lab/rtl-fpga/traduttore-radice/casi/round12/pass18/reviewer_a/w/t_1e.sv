module t_1e(input clk, input signed [7:0] a, output logic z); always_comb case ($signed(a[6:0])) inside [-10:-1]: z = 1; 8'd20: z = 1; default: z = 0; endcase endmodule
