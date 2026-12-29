module t(input clk, input [3:0] a, output y); function f(input x); f = x ^ a[0]; endfunction assign y = f(a[1+2]); endmodule
