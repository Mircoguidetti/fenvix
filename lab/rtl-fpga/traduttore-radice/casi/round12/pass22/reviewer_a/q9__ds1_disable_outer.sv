// ds1 disable outer
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin : o g = 0; for (int i = 0; i < 8; i++) begin : l if (a[i]) disable l; g = g + 1; if (g == 3) disable o; end g = g + 100; end always_comb begin automatic int n = 0; for (int i = 0; i < 8; i++) n += !a[i]; h = n >= 3 ? 3 : n + 100; end endmodule
