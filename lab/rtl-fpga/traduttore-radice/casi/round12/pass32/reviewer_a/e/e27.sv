// e27 && chain
module t(input clk, input [1:0] i, j, input f [0:2][0:2], output y); assign y = i < 3 && f[i][j] && j < 3; endmodule
