// out_r
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [31:0] x); logic signed [3:0] s; logic [7:0] r; k(x, r); return r; endfunction function automatic void k(input [31:0] x, output signed [3:0] y); y = x; endfunction assign g = f(a); assign h = {{4{a[3]}}, a[3:0]}; endmodule
