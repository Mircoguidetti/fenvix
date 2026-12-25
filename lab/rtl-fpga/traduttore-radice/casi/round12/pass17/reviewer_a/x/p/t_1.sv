module t_1(input clk, input [7:0] a, output [7:0] o); function automatic [7:0] f(input [7:0] x); f = 0; for (int i = 0; i < 8; i++) f[i+1] = x[i]; endfunction assign o = f(a); endmodule
