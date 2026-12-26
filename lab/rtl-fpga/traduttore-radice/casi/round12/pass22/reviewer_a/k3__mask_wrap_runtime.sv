// mask wrap runtime
module t(input [7:0] a, output [31:0] g, h); function automatic logic [7:0] mask(input logic [7:0] n); mask = 0; for (int i = 0; i < 4; i++) if (n[i]) mask[i + 6] = 1; endfunction assign g = mask(a); assign h = {a[1:0], 6'b0}; endmodule
