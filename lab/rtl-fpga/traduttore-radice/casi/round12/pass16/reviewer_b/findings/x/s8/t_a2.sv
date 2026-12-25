module t_a2(input a, b, output logic y); function f(input x); f = x & b; endfunction always @(a) y = f(a); endmodule //S a=1,b=0;b=1;a=0;a=1 //O y //W 0 0 0 1
