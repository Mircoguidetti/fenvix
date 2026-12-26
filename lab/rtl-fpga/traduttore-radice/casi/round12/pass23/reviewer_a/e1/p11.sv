//# p11
module t(input clk, input [7:0] a, output [31:0] o, output [31:0] p); logic [1:0][3:0] m [2:0][0:1]; always_comb foreach (m[i,j,k]) m[i][j][k] = a[3:0] ^ 4'(i*5 + j*3 + k); assign o = {m[2][0], m[1][1], $size(m), $size(m,2), 4'($left(m)), 4'($right(m,2))}; assign p = {$bits(m), $high(m, 3), 8'($increment(m)), 4'($low(m,4)), 4'($dimensions(m))}; endmodule
