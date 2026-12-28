module t(input clk, input c, input [2:0] n, input [9:0] f [0:3], output [3:0] y);  assign y = f[1][n*2 +: 4] ? f[1][n*2 +: 4] : 4'd3; endmodule
