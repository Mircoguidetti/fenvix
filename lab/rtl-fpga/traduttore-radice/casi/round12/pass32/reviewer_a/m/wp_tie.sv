module t(input clk, input c, input [2:0] n, input [4:0][19:0] f, output [3:0] y);  assign y = (n < 7) ? f[n] : 4'd1; endmodule
