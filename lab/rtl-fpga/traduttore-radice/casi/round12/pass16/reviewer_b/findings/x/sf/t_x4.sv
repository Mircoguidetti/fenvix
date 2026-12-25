module t_x4(input [7:0] g, output [7:0] y); function automatic [7:0] f(input [7:0] g); foreach (g[i]) f[i] = g[7-i]; endfunction assign y = f(g); endmodule
