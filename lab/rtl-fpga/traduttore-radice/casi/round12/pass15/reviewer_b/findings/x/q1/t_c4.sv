module t_c4(input clk, input [7:0] a, output logic [3:0] n); always_comb begin int i; logic f; i = 0; f = 0; while (i < 8 && !f) begin if (a[i]) f = 1; else i++; end n = i; end endmodule
