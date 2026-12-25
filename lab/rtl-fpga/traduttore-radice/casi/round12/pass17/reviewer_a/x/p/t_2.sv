module t_2(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i = 0; i < 8; i++) o[i+1] = a[i]; end endmodule
