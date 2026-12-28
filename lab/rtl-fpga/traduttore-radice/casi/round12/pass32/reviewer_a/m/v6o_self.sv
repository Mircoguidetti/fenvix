module t(input clk, input c, input [2:0] n, input [6:1] f, output [3:0] y);  assign y = (f[n] == 0) ? 4'd3 : f[n]; endmodule
