// uq1 unique if with else-if exclusive through ! and nested enum
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin g = 0; unique if (a[0]) g = 1; else if (a[1]) g = 2; else g = 3; end always_comb begin h = 0; if (a[0]) h = 1; else if (a[1]) h = 2; else h = 3; end endmodule
