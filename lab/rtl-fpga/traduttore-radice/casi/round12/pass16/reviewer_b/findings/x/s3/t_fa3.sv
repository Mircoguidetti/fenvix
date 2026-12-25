primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module sub1(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t_fa3(input a, input [3:0] b, output [3:0] y); function [3:0] f(input x); f = x ? b : 0; endfunction sub1 s(.i(f(a)), .o(y)); endmodule //S a=1,b=3;b=4;a=0;a=1 //O y //W 3 3 0 4
