module t #(parameter P = 0)(input logic [7:0] a, output logic [7:0] y); always_comb begin y = a; if (P) for (int i = 0; i < 8; i++) y[i] = a[7-i]; end endmodule
