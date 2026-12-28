// n8 with a loop
module t(input clk, input [1:0] n, input [2:0][2:0][3:0] f, output logic [2:0][3:0] y); always_comb for (int i = 0; i < 3; i++) y[i] = n < 3 ? f[i][n] : 4'd0; endmodule
