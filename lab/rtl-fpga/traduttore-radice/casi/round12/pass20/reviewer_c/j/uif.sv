module t_uif(input clk, input [2:0] a, output logic [1:0] o); always_comb begin unique if (a[0]) o = 1; else if (a[1]) o = 2; else if (a[2]) o = 3; end endmodule
