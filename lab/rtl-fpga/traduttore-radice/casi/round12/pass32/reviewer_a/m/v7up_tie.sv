module t(input clk, input c, input [2:0] n, input [0:6] f, output [3:0] y);  assign y = (n < 7) ? f[n] : 4'd1; endmodule
