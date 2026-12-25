module t_x3(input [7:0] g, output [7:0] y); function automatic [7:0] f(input [7:0] g); for (int i = 7; i >= 0; i--) f[i] = g[7-i]; endfunction assign y = f(g); endmodule
