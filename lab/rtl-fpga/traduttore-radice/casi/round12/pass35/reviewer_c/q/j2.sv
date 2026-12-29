module t(input clk, input [3:0] a, input [1:0] i, output y); function f(input x); f = x ^ a[0]; endfunction assign y = f(a[i]); endmodule
