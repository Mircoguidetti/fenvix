// m1 packed multi slices
module t(input [31:0] s, input [1:0] i, output [31:0] g, h, g1, h1, g2, h2, g3, h3); logic [3:0][7:0] m; logic [0:3][7:0] n; assign m = s; assign n = s; assign g = m[2:1]; assign h = s[23:8]; assign g1 = m[i[0] +: 2]; assign h1 = i[0] ? s[23:8] : s[15:0]; assign g2 = n[1 +: 2]; assign h2 = s[23:8]; assign g3 = n[2 -: 2]; assign h3 = s[23:8]; endmodule
