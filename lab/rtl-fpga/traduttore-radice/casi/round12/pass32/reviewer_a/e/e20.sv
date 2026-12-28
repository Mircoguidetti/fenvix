// e20 inc in cond
module t(input clk, input [2:0] i, input a, input [7:0] f [0:4], output logic [7:0] y); always_comb begin automatic logic [2:0] k = i; y = (k++ < 5) ? f[k] : 8'd9; end endmodule
