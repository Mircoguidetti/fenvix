// sc8 begin block var in automatic
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin automatic logic [7:0] v = a; if (a[0]) begin automatic logic [7:0] v = v + 1; g = v; end else g = v; end assign h = 0; endmodule
