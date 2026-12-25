module t_w6(input clk, input [7:0] a, output logic [7:0] o); logic en, full; logic [2:0] n; always_comb begin en = a[0] & ~full; n = a[3:1] + en; full = n == 7; o = {en, full, n}; end endmodule
