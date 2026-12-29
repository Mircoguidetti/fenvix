module t(input clk, input [3:0] a, b, output [3:0] w);
function f(input x); f = x ^ a[0]; endfunction and g(w[0], f(a[1]), b[0]); assign w[3:1]=0;
endmodule
