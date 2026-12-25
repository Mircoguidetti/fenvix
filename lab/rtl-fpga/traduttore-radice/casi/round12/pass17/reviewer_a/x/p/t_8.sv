module t_8(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i = 0; i < 8; i++) if (i < 7) o[i+1] = a[i]; end endmodule
