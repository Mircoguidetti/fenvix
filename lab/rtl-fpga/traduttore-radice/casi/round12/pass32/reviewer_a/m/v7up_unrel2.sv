module t(input clk, input c, input [2:0] n, input [0:6] f, output [3:0] y);  assign y = c ? 4'd1 : f[n]; endmodule
