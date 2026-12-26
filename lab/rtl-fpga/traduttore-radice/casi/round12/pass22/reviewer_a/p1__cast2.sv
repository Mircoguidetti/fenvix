// cast2
module t(input [31:0] s, output [7:0] g,h, output [7:0] g1,h1, output [7:0] g2,h2, output [7:0] g3,h3, output [31:0] g4,h4);
 logic [3:0][7:0] v; assign v = s; logic [31:0] w; assign w = s;
 assign g = 8'($signed(v) >>> 4); assign h = w[11:4];
 assign g1 = 8'(1 << v[0][2:0]); assign h1 = 1 << w[2:0];
 assign g2 = 8'(32'd1 << v); assign h2 = w < 8 ? 1 << w[2:0] : 0;
 assign g3 = 8'(100 >> v); assign h3 = w < 8 ? 100 >> w[2:0] : 0;
 assign g4 = 32'(v >> 4); assign h4 = w >> 4;
endmodule
