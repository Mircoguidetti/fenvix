module t_bb(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin if (a[0]) t = a; if (!a[0]) t = ~a; o = t; end endmodule
