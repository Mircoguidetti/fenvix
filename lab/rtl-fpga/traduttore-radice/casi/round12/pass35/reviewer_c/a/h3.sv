module t(input [3:0] a, output [3:0] y); function f(input x); f = x ^ a[0]; endfunction for (genvar i=0;i<4;i++) assign y[i] = f(a[i]); endmodule
