module t(input [15:0] a, input c, output logic [15:0] y); always_comb begin y = 0; for (int g = 0; g < 4; g++) if (g == 0) y[g] = c; else y[g] = a[g-1]; end endmodule
