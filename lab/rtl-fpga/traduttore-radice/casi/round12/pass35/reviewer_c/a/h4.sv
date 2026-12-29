module t(input [3:0] a, output y); wire logic m[0:1]; assign m[0]=a[0]; assign m[1]=a[1]; function f(input x); f = x ^ m[0]; endfunction assign y = f(m[1]); endmodule
