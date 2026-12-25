module sh(input [99:0] a, input [6:0] n, output [15:0] y); assign y = a[n +: 16]; endmodule
module t(input [99:0] a, input [6:0] n, output [15:0] y, z, v); sh p(a, n, y); sh q(a, 7'd90, z); sh r(a, 7'd10, v); endmodule
