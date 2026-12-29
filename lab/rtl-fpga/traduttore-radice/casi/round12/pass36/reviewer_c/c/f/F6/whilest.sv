module t(input logic [15:0] a, output logic [4:0] n); always_comb begin int i; i = 0; while (i < 16 && !a[i]) i++; n = i; end endmodule
