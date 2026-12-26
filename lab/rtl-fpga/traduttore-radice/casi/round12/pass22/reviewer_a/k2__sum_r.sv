// sum_r
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic [3:0] m [2]; m[0] = x; m[1] = x; return m.sum(); endfunction assign g = f(a); assign h = 4'(a[3:0]*2); endmodule
