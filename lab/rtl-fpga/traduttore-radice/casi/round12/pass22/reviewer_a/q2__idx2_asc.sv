// idx2 asc
module t(input [7:0] a, output [15:0] g, h); logic [0:7] v; assign v = a; assign g = {v[2 +: 3], v[5 -: 3], v[a[2:0]], v[1:4]}; assign h = {a[5:3], a[4:2], a[7 - a[2:0]], a[6:3]}; endmodule
