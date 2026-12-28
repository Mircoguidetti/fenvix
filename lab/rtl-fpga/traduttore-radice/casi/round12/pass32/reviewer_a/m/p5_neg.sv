module t(input clk, input c, input [2:0] n, input [4:0][3:0] f, output [3:0] y);  assign y = (n >= 5) ? 4'd1 : f[n]; endmodule
