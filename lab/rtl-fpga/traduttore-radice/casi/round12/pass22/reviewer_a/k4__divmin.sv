// divmin
module t(input [7:0] a, output [31:0] g, h); function automatic int f(input int x); return x / -1; endfunction localparam P = f(32'h80000000); assign g = P; assign h = 32'h80000000; endmodule
