module r26(input [7:0] a, output logic [3:0] y); always_comb begin int k = 0; for (int i = 0; i < 8; i++) if (a[i]) k++; y = k[3:0]; end endmodule
