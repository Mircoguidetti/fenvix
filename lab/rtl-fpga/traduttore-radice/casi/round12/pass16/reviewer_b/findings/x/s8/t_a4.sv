module t_a4(input a, b, output logic y); wire w = f(a); function f(input x); f = x ^ b; endfunction assign y = w; endmodule //S a=1,b=0;b=1;a=0;a=1 //O y //W 1 1 1 0
