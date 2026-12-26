// w1 shift by wide
module t(input [31:0] s, input [39:0] n, output [31:0] g, h, g1, h1, output [79:0] g2, h2); assign g = s << n; assign h = n > 31 ? 0 : s << n[4:0]; assign g1 = $signed(s) >>> n; assign h1 = n > 31 ? {32{s[31]}} : {{32{s[31]}}, s} >> n[4:0]; assign g2 = {48'h1, s} >> n; assign h2 = n > 79 ? 0 : {48'h1, s} >> n[6:0]; endmodule
