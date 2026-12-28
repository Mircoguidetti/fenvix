module t(input clk, input c, input [2:0] n, input [21:0] f, output [3:0] y);  assign y = c ? 4'd1 : f[n+20 -: 4]; endmodule
