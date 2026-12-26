// m2 packed asc var
module t(input [31:0] s, input [1:0] i, output [31:0] g, h, g1, h1, g2, h2); logic [0:3][0:7] n; assign n = s; assign g = n[i][2:4]; assign h = 3'(s >> (8 * (3 - i) + 3)); assign g1 = n[i][i -: 1]; assign h1 = s[8 * (3 - i) + 7 - i]; assign g2 = n[i[0] +: 2]; assign h2 = i[0] ? s[23:8] : s[31:16]; endmodule
