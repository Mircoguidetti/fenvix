module t_x2(input [7:0] g, output [7:0] y); function automatic [7:0] f(input [7:0] g); int i; for (i = 0; i < 8; i++) f[i] = g[7-i]; endfunction assign y = f(g); endmodule
