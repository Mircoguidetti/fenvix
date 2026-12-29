module t(input clk, input [7:0] a, output logic [7:0] y); always_comb for (int i=$left(a); i>=$right(a); i--) y[i] = ^(a >> i); endmodule
