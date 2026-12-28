// n5 guarded nested
module t(input clk, input [1:0] n, k, input [2:0][2:0][3:0] f, output logic [3:0] y); assign y = n < 3 ? (k < 3 ? f[k][n] : 4'd1) : 4'd0; endmodule
