module t(input clk, input c, input [2:0] n, input [21:0] f, output [3:0] y);  assign y = f[n +: 4] ? f[n +: 4] : 4'd3; endmodule
