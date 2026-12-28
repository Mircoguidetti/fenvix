// e21 inc in and
module t(input clk, input [2:0] i, input a, input f [0:4], output logic y); always_comb begin automatic logic [2:0] k = i; y = (k++ < 5) && f[k]; end endmodule
