module t(input logic [7:0] a [4], output logic [7:0] y); always_comb begin y = a[0]; foreach (a[i]) if (a[i] > y) y = a[i]; end endmodule
