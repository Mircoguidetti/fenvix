primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module t_fa1(input a, b, output y); function f(input x); f = x & b; endfunction assign y = f(a); endmodule //S a=1,b=0;b=1;a=0;a=1 //O y //W 0 0(stale) 0 1
module t_fa2(input [3:0] b, output [3:0] y); function [3:0] f(input x); f = b + 1; endfunction assign y = f(0); endmodule //S b=3;b=4 //O y //W x-ish or 1, never changes
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_fa3(input a, input [3:0] b, output [3:0] y); function [3:0] f(input x); f = x ? b : 0; endfunction sub1 s(.i(f(a)), .o(y)); endmodule //S a=1,b=3;b=4;a=0;a=1 //O y //W 3 3 0 4
module t_pw1(input signed [3:0] a, input signed [2:0] b, output signed [7:0] y); assign y = a ** b; endmodule //S a=2,b=7;a=15,b=5;a=1,b=6;a=13,b=3;a=15,b=6 //O y //W 0 ff(-1**-3) 1 e5(-27) 1
module t_sh1(input [7:0] a, input signed [3:0] b, output [7:0] y, z, w); assign y = a << b; assign z = $signed(a) >>> b; assign w = a >> b; endmodule //S a=129,b=15;a=129,b=1 //O y,z,w //W 0 ff 0 ; 2 c0 40
module t_un1(input [3:0] a, input [1:0] s, output logic [3:0] y); typedef struct packed {logic [1:0] h; logic [1:0] l;} st; st m; always_comb begin m = '{l: s, default: '1}; y = m ^ a; end endmodule //S a=0,s=1 //O y //W d
module t_fe1(input [15:0] v, output logic [15:0] y); logic [3:0] m [1:0][0:1]; always_comb begin y = 0; {m[1][0], m[1][1], m[0][0], m[0][1]} = v; foreach (m[i, j]) y = (y << 4) | m[i][j]; end endmodule //S v=4660 //O y //W 1234
module t_st2(input [15:0] v, output [15:0] y, z, output [10:0] w); assign y = {<<4{v}}; assign z = {<<8{v}}; assign w = {<<3{v[10:0]}}; endmodule //S v=4660 //O y,z,w //W 4321 3412 ; v[10:0]=0x234=01000110100 -> from the right by 3: 100 110 000... (3 slices 100,110,000 then 01)=10011000001=4c1
module t_ud1(input a, b, s, output y); mux2 m(y, a, b, s); endmodule //S a=1,b=0,s=0;s=1;b=1;a=0;s=0 //O y //W 1 0 1 1 0
module t_ci1(input [7:0] a, output logic [1:0] y); always_comb case (a) inside [1:5]: y = 1; 8'b1???_0000: y = 2; default: y = 3; endcase endmodule //S a=0;a=3;a=144;a=200 //O y //W 3 1 2 3
module t_ca1(input signed [2:0] a, output [7:0] y, z, output signed [7:0] w); assign y = 5'(a); assign z = 8'(a); assign w = signed'({1'b1, a}); endmodule //S a=4 //O y,z,w //W 5'(-4)=11100 signed cast keeps sign: fc ; fc ; {1100}=-4 fc
module t_tr1(input clk, input signed [7:0] a, input [2:0] b, input s, output signed [15:0] y, output [15:0] z); assign y = s ? a : b; assign z = s ? a : -8'sd1; endmodule //S a=255,b=7,s=1;s=0 //O y,z //W y 00ff (unsigned mix) 7 ; z ffff ffff
module t_nr1(input [7:0] a, output [7:0] y, output z); assign y = -a / 2; assign z = !a == ~|a; endmodule //S a=2 //O y,z //W y: ctx 32b: (2^32-2)/2 = 7fffffff -> ff ; 1
module t_nr2(input [7:0] a, output [31:0] y); assign y = -a / 2; endmodule //S a=2 //O y //W 7fffffff
