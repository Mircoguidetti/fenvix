// idx1 neg range
module t(input [7:0] a, output [7:0] g, h); logic [-1:-8] v; assign v = a; assign g = {v[-1], v[-4 -: 3], v[-8 +: 4]}; assign h = {a[7], a[4:2], a[3:0]}; endmodule
