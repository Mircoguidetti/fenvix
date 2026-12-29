module t(input clk, input [3:0] a, output y); function f(input x); f = x ^ a[0]; endfunction wire y1 = f(a[1]); wire y2 = a[0] | f(a[2]); assign y = y1 ^ y2; endmodule
