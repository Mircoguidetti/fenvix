module t_w4(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin if (a[0]) o = t; else o = 0; t = a; end endmodule
