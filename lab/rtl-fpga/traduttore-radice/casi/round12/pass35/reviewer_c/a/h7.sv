module m(input x, output y); assign y = x; endmodule
module t(input [3:0] a, output y); function f(input x); f = x ^ a[0]; endfunction m u(.x(f(a[3])), .y(y)); endmodule
