module t(input clk, input [7:0] a, b, output logic [7:0] y); always_comb begin automatic int k = 0; y = 0; for (int i = 0; i < 8; i++) if (a[i]) y[k++] = b[i]; end endmodule
