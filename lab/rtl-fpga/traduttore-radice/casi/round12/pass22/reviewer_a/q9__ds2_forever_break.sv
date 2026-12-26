// ds2 forever break
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin int i; i = 0; forever begin if (i == 8) break; if (a[i]) break; i++; end g = i; end always_comb begin h = 8; for (int i = 7; i >= 0; i--) if (a[i]) h = i; end endmodule
