module t_c(input clk, input [7:0] a, output logic [7:0] o); wire [95:0] m = '1; wire [6:0] n = 90; logic [6:0] c; always_comb begin c = n; if (a[0]) c = 7'd3; o = m[c +: 8]; end endmodule
