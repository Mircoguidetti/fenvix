// n1 guarded by if
module t(input clk, input [1:0] n, input [2:0][2:0][3:0] f, output logic [3:0] y); always_comb begin y = 0; if (n < 3) y = f[1][n]; end endmodule
