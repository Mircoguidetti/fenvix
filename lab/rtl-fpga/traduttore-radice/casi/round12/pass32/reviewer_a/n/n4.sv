// n4 guarded by if, both indices
module t(input clk, input [1:0] n, k, input [2:0][2:0][3:0] f, output logic [3:0] y); always_comb begin y = 0; if (n < 3 && k < 3) y = f[k][n]; end endmodule
