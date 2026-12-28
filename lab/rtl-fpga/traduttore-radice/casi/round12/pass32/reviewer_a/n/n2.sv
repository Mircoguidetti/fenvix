// n2 guarded by ?:
module t(input clk, input [1:0] n, input [2:0][2:0][3:0] f, output logic [3:0] y); assign y = n < 3 ? f[1][n] : 4'd0; endmodule
