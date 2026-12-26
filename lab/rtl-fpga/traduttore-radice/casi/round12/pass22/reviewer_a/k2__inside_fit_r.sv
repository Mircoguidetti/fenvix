// inside_fit_r
module t(input [7:0] a, output [31:0] g, h); function automatic logic [31:0] f(input logic [2:0] x); return x inside {[4:8]}; endfunction assign g = f(a); assign h = a[2]; endmodule
