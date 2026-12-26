// const fn deep: calls another with pow
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input int x); return $clog2(x) + 2 ** (x % 5) + x ** 2; endfunction localparam P = f(13); assign g = P; assign h = 4 + 8 + 169; endmodule
