module t(input [3:0] a, output y); parameter P=3; function f(input x); f = x ^ a[0]; endfunction assign y = f(a[P]); endmodule
