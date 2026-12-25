module t_x1(input clk, input [3:0] a, b, input [31:0] v, input w, output reg [7:0] y, z, q, output [31:0] h);
  reg [7:0] m [0:31]; integer i; initial for (i = 0; i < 32; i = i + 1) m[i] = i;
  always @(posedge clk) begin if (w) m[a+b] <= v; y <= m[a+b]; z <= v[a+b]; q <= v[a+b +: 4]; end assign h = v << (a+b);
endmodule
module t_x2(input clk, input [3:0] a, b, input signed [3:0] s, output reg [7:0] y, z, q, w);
  always @* begin y = (a+b) ? 1 : 2; if (a+b) z = 1; else z = 0; q = {!(a+b), (a+b) && 1, &(a+b), ^(a+b), |(a+b), $signed(a+b) < 0}; w = 2 ** (a[1:0]+b[1:0]); end
endmodule
module t_x3(input clk, input [3:0] a, b, output reg [7:0] y, z, q, w);
  reg [3:0] t; always @(posedge clk) begin y = 0; t = a; while (t + b) begin t = t + 1; y = y + 1; if (y > 20) t = -b; end z <= $clog2(a+b); q <= $countones(a+b); w <= {4{a+b}}; end
endmodule
module t_x4(input clk, input [3:0] a, b, input signed [3:0] s, output reg [7:0] y, z, q, w);
  always @* begin case (a+b) 0: y = 1; 16: y = 2; default: y = 3; endcase case (1'b1) a+b > 15: z = 1; a+b == 0: z = 2; (a-b): z = 4; default: z = 3; endcase
   case ({a+b}) 5'd16: q = 1; 0: q = 2; default: q = 0; endcase case (a) b+4'd1: w = 1; s: w = 2; default: w = 3; endcase end
endmodule
module t_x5(input clk, input [3:0] a, b, input signed [3:0] s, u, output reg [15:0] y, z, q, w);
  always @* begin y = s * u; z = s * b; q = (s + u) / 2; w = (s + u) >>> 1; end
endmodule
module t_x6(input clk, input [3:0] a, b, input signed [3:0] s, u, output reg [15:0] y, z, q, w);
  always @* begin y = a > s; z = s > u ? s : a; q = s > u ? s : u; w = (s < 0) + (a - b < 0) + (s == a); end
endmodule
module t_x7(input clk, input [3:0] a, b, input signed [3:0] s, u, output reg [15:0] y, z, q, w);
  always @* begin y = ~a & 16'hffff; z = !a; q = -a; w = ~^a + ~|b; end
endmodule
module t_x8(input clk, input [7:0] a, b, output reg [15:0] y, z, q, w);
  always @* begin y = a - b; z = {a - b}; q = (a - b) >> 4; w = a * b >> 8; end
endmodule
module t_x9(input clk, input [7:0] a, b, output [15:0] y, z, q);
  parameter [3:0] P = 9; parameter Q = -4'sd2; parameter signed [3:0] R = 4'd12; assign y = a + P; assign z = a + Q; assign q = R + 16'sd0;
endmodule
module t_xa(input clk, input [2:0] a, output reg [7:0] y, z, w);
  reg [7:0] r [0:5]; integer i; always @(posedge clk) begin r[a] <= a; for (i = 0; i < 5; i = i + 1) r[i+1] <= r[i]; y <= r[5]; end
endmodule
module t_xb(input clk, input rst, input [7:0] a, output reg [7:0] y, z);
  always @(posedge clk or posedge rst) begin if (rst) begin y <= 0; end else y <= y + a; z <= y; end
endmodule
module t_xc(input clk, input rst, input [7:0] a, output reg [7:0] y, z);
  always @(posedge clk or negedge rst) begin y <= y + a; if (!rst) y <= 0; end always @(negedge rst) z <= y;
endmodule
module t_xd(input clk, input en, input [7:0] a, output reg [7:0] y, z);
  reg e; always @(clk or en) if (!clk) e = en; wire g = clk & e; always @(posedge g) y <= a; always @(negedge g) z <= y;
endmodule
module t_xe(input clk, input [7:0] a, output reg [7:0] y, output reg [7:0] z);
  reg [1:0] d = 0; always @(posedge clk) d <= d + 1; wire c4 = d[1]; always @(posedge c4) y <= a; always @(posedge clk) z <= y;
endmodule
module t_xf(input clk, input [7:0] a, output reg [7:0] y, output reg [7:0] z);
  reg [7:0] t; always @(posedge clk) begin t = a; t = t + 1; y <= t; end always @(posedge clk) z <= t;
endmodule
module t_xg(input clk, input [3:0] n, input [7:0] a, output reg [7:0] y);
  reg [15:0] t; integer i; always @* begin t = a; for (i = 0; i < n; i = i + 1) t = {t[14:0], t[15] ^ t[3]}; y = t[15:8] ^ t[7:0]; end
endmodule
module t_xh(input clk, input [3:0] a, b, input s, output [7:0] y, z);
  wire [3:0] t; bufif1 g[3:0](t, a, s); bufif0 h[3:0](t, b, s); assign y = t; tri [3:0] u; assign u = s ? a : 4'bz; assign u = s ? 4'bz : b; assign z = u;
endmodule
module t_xi(input clk, input [3:0] a, b, input s, output [7:0] y, z);
  wire x1, x2; and #1 (x1, a[0], b[0], s); xnor (x2, a[1], b[1], s); assign y = {x1, x2}; nand n[1:0](z[1:0], a[3:2], b[1:0]); assign z[7:2] = 0;
endmodule
module t_xj(input clk, input [7:0] a, output [7:0] y, z);
  assign y = a[7:4] + a[3:0] + 1'b1; assign z = (a[7:4] + a[3:0]) + 1'b1 > 4'd15 ? 8'd1 : 8'd0;
endmodule
