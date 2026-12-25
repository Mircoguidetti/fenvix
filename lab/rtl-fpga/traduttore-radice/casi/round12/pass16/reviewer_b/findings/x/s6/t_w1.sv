module t_w1(input [3:0] g, output [3:0] y); function automatic logic [3:0] f(input logic [3:0] g); for (int i = 0; i < 4; i++) f[i] = ^(g >> i); endfunction assign y = f(g); endmodule
