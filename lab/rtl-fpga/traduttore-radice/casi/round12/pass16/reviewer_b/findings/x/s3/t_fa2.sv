primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module t_fa2(input [3:0] b, output [3:0] y); function [3:0] f(input x); f = b + 1; endfunction assign y = f(0); endmodule //S b=3;b=4 //O y //W x-ish or 1, never changes
