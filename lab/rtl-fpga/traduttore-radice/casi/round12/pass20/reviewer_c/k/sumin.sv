module t_sumin(input clk, input [7:0] a, output logic [7:0] o); logic f [8]; always_comb foreach (f[i]) f[i] = a[i]; assign o = f.sum() + 8'd1; endmodule
