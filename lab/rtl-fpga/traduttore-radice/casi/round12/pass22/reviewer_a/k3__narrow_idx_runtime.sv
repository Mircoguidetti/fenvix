// narrow idx runtime
module t(input [7:0] a, output [31:0] g, h); function automatic logic [7:0] mask(input logic [3:0] n); mask = 0; mask[n] = 1; endfunction assign g = mask(a[3:0]); assign h = a[3] ? 0 : 1 << a[2:0]; endmodule
