// e26 2D both
module t(input clk, input [1:0] i, j, input [7:0] f [0:2][0:2], output [7:0] y); assign y = i < 3 && j < 3 ? f[i][j] : 8'd3; endmodule
