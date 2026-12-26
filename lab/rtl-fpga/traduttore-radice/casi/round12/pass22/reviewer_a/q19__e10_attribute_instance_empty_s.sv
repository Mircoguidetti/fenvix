// e10 attribute instance & empty stmts
module t(input [7:0] a, output logic [7:0] g, h); always_comb begin ;; g = a; ; if (a[0]) ; else g = 0; end assign h = a[0] ? a : 0; endmodule
