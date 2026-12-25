module t_p1(input a, b, output logic y, output logic [1:0] t); always_comb begin t[1] = a; y = t[0]; t[0] = b; end endmodule //S a=1,b=0;b=1;b=0 //O y,t //W y x(0) 0 1
module t_p2(input [3:0] a, b, output logic [3:0] y); typedef struct packed {logic [3:0] op; logic en;} c_t; c_t c; always_comb begin c.op = a; y = c.en ? c.op : 0; c.en = |b; end endmodule //S a=5,b=0;b=1;b=0 //O y //W 0 0 5
module t_p3(input [3:0] a, b, output logic [3:0] y); typedef struct packed {logic [3:0] op; logic en;} c_t; c_t c; always_comb begin c = '0; y = c.en ? a : 0; c.en = |b; end endmodule //S a=5,b=0;b=1;b=0 //O y //W 0 0 0
module t_p4(input [15:0] v, input [1:0] s, output [3:0] y); logic [3:0] m [4]; always_comb for (int i = 0; i < 4; i++) m[i] = v[i*4 +: 4]; assign y = m[s]; endmodule
module t_p5(input [3:0] a, b, output logic [3:0] y); logic en; always_comb begin y = 0; if (en) y = a; case (b) 1: en = 1; default: en = 0; endcase end endmodule //S a=5,b=0;b=1;b=0 //O y //W 0 0 5
module t_p6(input [3:0] a, b, output logic [3:0] y, output [3:0] z); logic [3:0] n; function [3:0] f(input [3:0] x); f = x ^ n; endfunction always_comb begin y = f(a); n = b; end assign z = n; endmodule //S a=5,b=0;b=1;b=0 //O y //W 5 5 4
module t_p7(input [3:0] a, b, output logic [3:0] y); logic [3:0] n, k; always_comb begin k = a; y = k ^ n; end always_comb n = b; endmodule //S a=5,b=0;b=1 //O y //W 5 4
