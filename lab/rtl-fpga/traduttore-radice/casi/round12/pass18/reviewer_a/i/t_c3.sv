module t_c3(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a) inside [-8'sd100:-8'sd1]: z = 1; [8'sd0:8'sd9]: z = 2; 8'd10: z = 3; default: z = 0; endcase endmodule
