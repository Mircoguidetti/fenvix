primitive mux2(output y, input a, b, s); table 0 ? 0 : 0; 1 ? 0 : 1; ? 0 1 : 0; ? 1 1 : 1; endtable endprimitive
module t_fa1(input a, b, output y); function f(input x); f = x & b; endfunction assign y = f(a); endmodule //S a=1,b=0;b=1;a=0;a=1 //O y //W 0 0(stale) 0 1
