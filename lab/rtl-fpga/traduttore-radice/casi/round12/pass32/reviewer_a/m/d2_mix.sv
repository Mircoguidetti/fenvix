module t(input clk, input c, input [2:0] n, input [2:0][2:0][3:0] f, output [3:0] y);  assign y = (n != 7 && c) ? f[1][n] : 4'd1; endmodule
