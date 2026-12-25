module t_xprop(input clk, input [7:0] d, input s, output logic [7:0] y); always_comb begin y = 'x; if (s) y = d; end endmodule
