module t_c2(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a >>> 1) inside [-128:-1]: z = 1; [0:9]: z = 2; 8'd10: z = 3; default: z = 0; endcase endmodule
