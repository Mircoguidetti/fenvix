module k5(input clk, input [8:0] a, b, output logic [7:0] y); always_comb begin automatic int k = 0; y = 0; for (int i = 0; i < 9; i++) if (a[i]) y[k++] = b[i]; end endmodule
module k6(input clk, input [7:0] a, b, output logic [7:0] y); always_comb begin automatic int k = 0; y = 0; for (int i = 0; i < 8; i++) if (a[i]) y[++k] = b[i]; end endmodule
module k7(input clk, input [7:0] a, b, output logic [7:0] y); always_comb begin automatic logic [2:0] k = 0; y = 0; for (int i = 0; i < 8; i++) if (a[i]) y[k++ + 1] = b[i]; end endmodule
