module t(input clk, input [3:0] a, output [1:0] y); for (genvar g=0; g<2; g++) begin function f(input x); f = x ^ a[0]; endfunction assign y[g] = f(a[g+1]); end endmodule
