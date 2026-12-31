module t(input logic [7:0] a, output logic [7:0] y); logic d; always_comb begin d = 0; y = a; if (d) for (int i = 0; i < 8; i++) y[i] = a[7-i]; end endmodule
