module t_w1(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; function [7:0] f(); return t + 1; endfunction always_comb begin o = f(); t = a; end endmodule
module t_w2(input clk, input [7:0] a, output logic [7:0] o); logic [1:0] v; always_comb begin v[0] = v[1]; v[1] = a[0]; o = v; end endmodule
module t_w3(input clk, input [7:0] a, output logic [7:0] o); struct packed {logic [3:0] x, y;} s; always_comb begin o = s.x; s.x = a[3:0]; s.y = a[7:4]; end endmodule
module t_w4(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin if (a[0]) o = t; else o = 0; t = a; end endmodule
module t_w5(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin o = 0; for (int i = 0; i < 8; i++) if (t[i]) o = i; t = ~a; end endmodule
module t_w6(input clk, input [7:0] a, output logic [7:0] o); logic en, full; logic [2:0] n; always_comb begin en = a[0] & ~full; n = a[3:1] + en; full = n == 7; o = {en, full, n}; end endmodule
module t_w7(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t; always_comb begin o <= t; t <= a; end endmodule
module t_w8(input clk, input [7:0] a, output logic [7:0] o); logic [7:0] t, u; always_comb begin case (t[1:0]) 0: o = a; 1: o = u; default: o = 3; endcase t = a >> 2; u = ~a; end endmodule
