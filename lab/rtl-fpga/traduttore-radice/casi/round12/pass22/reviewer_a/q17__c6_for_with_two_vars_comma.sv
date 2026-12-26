// c6 for with two vars & comma
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin for (int i = 0, j = 7; i < 8; i++, j--) g[i] = a[j]; end always_comb h = {<<{a}}; endmodule
