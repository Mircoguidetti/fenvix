// div by zero in const, neg mod
module t(input [7:0] a, output [31:0] g, h); function automatic int mk(input int x); return x / 3 + x % 4 - (x >>> 1); endfunction localparam int M = mk(-7); assign g = M; assign h = -2 - 3 + 4; endmodule
