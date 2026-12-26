// lt1 let
module t(input [7:0] a, b, output [15:0] g, h); let m(x, y) = x + y; assign g = m(a, b) >> 1; assign h = (16'(a) + b) >> 1; endmodule
