module t_x1(input [7:0] g, output [7:0] y); function [7:0] f(input [7:0] g); for (int i = 0; i < 8; i++) f[i] = g[7-i]; endfunction assign y = f(g); endmodule
module t_x2(input [7:0] g, output [7:0] y); function automatic [7:0] f(input [7:0] g); int i; for (i = 0; i < 8; i++) f[i] = g[7-i]; endfunction assign y = f(g); endmodule
module t_x3(input [7:0] g, output [7:0] y); function automatic [7:0] f(input [7:0] g); for (int i = 7; i >= 0; i--) f[i] = g[7-i]; endfunction assign y = f(g); endmodule
module t_x4(input [7:0] g, output [7:0] y); function automatic [7:0] f(input [7:0] g); foreach (g[i]) f[i] = g[7-i]; endfunction assign y = f(g); endmodule
