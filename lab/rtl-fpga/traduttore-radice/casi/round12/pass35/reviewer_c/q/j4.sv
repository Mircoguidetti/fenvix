module t(input clk, input [3:0] a, output y); localparam P = 3; function f(input x); f = x ^ a[P]; endfunction assign y = f(a[P]); endmodule
