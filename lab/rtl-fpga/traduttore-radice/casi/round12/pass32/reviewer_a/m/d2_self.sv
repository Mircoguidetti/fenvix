module t(input clk, input c, input [2:0] n, input [2:0][2:0][3:0] f, output [3:0] y);  assign y = (f[1][n] == 0) ? 4'd3 : f[1][n]; endmodule
