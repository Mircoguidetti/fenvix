// e19 index changed between
module t(input clk, input [2:0] i, input a, input [7:0] f [0:4], output logic [7:0] y); always_comb begin automatic logic [2:0] k = i; y = 0; if (k < 5) begin k = k + 3; y = f[k]; end end endmodule
