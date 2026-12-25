module t_w1(input [3:0] g, output [3:0] y); function automatic logic [3:0] f(input logic [3:0] g); for (int i = 0; i < 4; i++) f[i] = ^(g >> i); endfunction assign y = f(g); endmodule
module t_w2(input [3:0] g, output logic [3:0] y); always_comb for (int i = 0; i < 4; i++) y[i] = ^(g >> i); endmodule
module t_w3(input clk, input [3:0] g, output logic [3:0] y); function automatic logic [3:0] f(input logic [3:0] g); for (int i = 0; i < 4; i++) f[i] = ^(g >> i); endfunction always_ff @(posedge clk) y <= f(g); endmodule
module t_w4(input [15:0] g, output [15:0] y); function automatic logic [15:0] f(input logic [15:0] g); logic [15:0] t; for (int i = 0; i < 2; i++) t[8*i +: 8] = g[8*(1-i) +: 8]; return t; endfunction assign y = f(g); endmodule
module t_w5(input [7:0] g, output logic [7:0] y); task automatic rv(input logic [7:0] a, output logic [7:0] b); for (int i = 0; i < 8; i++) b[7-i] = a[i]; endtask always_comb rv(g, y); endmodule
