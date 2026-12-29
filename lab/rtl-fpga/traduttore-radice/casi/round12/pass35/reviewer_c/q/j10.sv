module t(input clk, input [3:0] a, output y); function f(input x); f = x ^ a[2]; endfunction assign y = f(a[1 +: 1]) & (|a[3:1]); endmodule
