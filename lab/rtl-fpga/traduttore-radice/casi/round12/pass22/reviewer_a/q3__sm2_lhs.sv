// sm2 lhs
module t(input [15:0] a, output [15:0] g, h); logic [3:0] x; logic [11:0] y; assign {<<4{x, y}} = a; assign g = {x, y}; assign h = {a[3:0],a[7:4],a[11:8],a[15:12]}; endmodule
