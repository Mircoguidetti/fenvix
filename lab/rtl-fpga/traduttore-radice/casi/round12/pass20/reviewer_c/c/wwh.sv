module t_wwh(input clk, input [7:0] a, output logic [3:0] o); always_comb begin int i; i = 0; while (i < 8 && !a[i]) i++; o = i[3:0]; end endmodule
