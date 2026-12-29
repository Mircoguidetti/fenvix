module t(input clk, input [15:0] a, b, c, output logic [1:0] y); always_comb if (a == b && b < c) y = 1; else if (a == c && c > b) y = 2; else y = 0; endmodule
