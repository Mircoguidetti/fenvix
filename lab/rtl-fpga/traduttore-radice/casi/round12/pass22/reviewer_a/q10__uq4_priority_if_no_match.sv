// uq4 priority if no match
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin g = 9; priority if (a[0]) g = 1; else if (a[1]) g = 2; end always_comb begin h = 9; if (a[0]) h = 1; else if (a[1]) h = 2; end endmodule
