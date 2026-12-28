module t(input clk, input c, input [2:0] n, input [5:0][2:0] f, output [3:0] y);  assign y = (n < 6) ? f[n] : 4'd1; endmodule
