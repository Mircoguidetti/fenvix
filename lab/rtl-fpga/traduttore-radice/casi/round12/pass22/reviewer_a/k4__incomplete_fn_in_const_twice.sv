// incomplete fn in const twice
module t(input [7:0] a, output [31:0] g, h); function int f(input int x); if (x[0]) f = 5; endfunction localparam P = f(1), Q = f(2); assign g = P + Q; assign h = 5; endmodule
