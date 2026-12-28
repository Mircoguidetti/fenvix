module t(input clk, input c, input [2:0] n, input [69:0] f, output [3:0] y);  assign y = (n >= 4) ? 4'd1 : f[n*16 +: 8]; endmodule
