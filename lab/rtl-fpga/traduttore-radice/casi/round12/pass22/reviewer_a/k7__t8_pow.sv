// t8 pow
module t(input [7:0] a, output [7:0] g, h); localparam int W = 4; localparam N = type(W)'(3) ** 2; assign g = a ^ N; assign h = a ^ 9; endmodule
