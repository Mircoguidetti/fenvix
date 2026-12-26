// static fn out in const
module t(input [7:0] a, output [31:0] g, h); function int f(input int x); f = 7; if (x[0]) f = 1; endfunction localparam P = f(1), Q = f(2); assign g = P + Q; assign h = 8; endmodule
