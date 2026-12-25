module t_g1(input clk, input [7:0] a, output reg [7:0] y, z);
  reg [1:0] m = 2, k = 1; reg [7:0] v = 7; always @(m, k) v = m + k; always @(posedge clk) begin k <= 1; y <= v + a; end
endmodule
module t_g2(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 0; reg [7:0] v = 7; always @(*) case (m) 0: v = 3; 1: v = 5; default: v = 9; endcase always @(posedge clk) begin m <= m + a[0]; y <= v; end
endmodule
module t_g3(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 0; reg [7:0] v; initial v = 7; always @(*) v = m + 1; always @(posedge clk) begin m <= m + a[0]; y <= v; end
endmodule
module t_g4(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 0; reg [7:0] v = 7; wire [1:0] n = m; always @(*) v = n + 1; always @(posedge clk) begin m <= m + a[0]; y <= v; end
endmodule
module t_g5(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 0; reg [7:0] v = 7; wire [1:0] n = ~m; always @(*) v = n + 1; always @(posedge clk) begin m <= m + a[0]; y <= v; end
endmodule
module t_g6(input clk, input [7:0] a, output reg [7:0] y);
  reg [1:0] m = 0; reg [7:0] v = 7; always @(*) v = u.w; sg u(m); always @(posedge clk) begin m <= m + a[0]; y <= v; end
endmodule
module sg(input [1:0] m); reg [7:0] w = 4; always @(m) w = m; endmodule
module t_g7(input clk, input [7:0] a, output [7:0] y);
  reg [1:0] m = 0; reg [7:0] v = 7; always @(*) v = m; assign y = v ^ a;
endmodule
module t_g8(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] v = 7; reg [1:0] m [0:1]; initial begin m[0] = 1; m[1] = 2; end always @(*) v = m[0]; assign y = v ^ a;
endmodule
module t_g9(input clk, input [7:0] a, output [7:0] y);
  ssub #(3) u(.a(2'd2), .c(clk), .y(y));
endmodule
module ssub #(parameter W=1)(input [1:0] a, input c, output reg [7:0] y = 9); always @(a) y = a + W; endmodule
module t_ga(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] v = 7; parameter P = 3; always @(P) v = P; assign y = v;
endmodule
module t_gb(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] v = 7; reg en = 1; always @(en or a) if (en) v = 1; assign y = v + a;
endmodule
module t_gc(input clk, input [7:0] a, output [7:0] y);
  reg [7:0] c = 0; reg [7:0] n = 5; always @* begin n = c; if (c == 3) n = 0; else n = c + 1; end always @(posedge clk) c <= n; assign y = c;
endmodule
module t_gd(input clk, input [7:0] a, output reg [7:0] y = 0);
  reg [3:0] st = 0, nx = 0; always @* case (st) 0: nx = 4; 4: nx = a[0] ? 5 : 4; default: nx = 0; endcase always @(posedge clk) begin st <= nx; y <= st; end
endmodule
module t_ge(input clk, input [7:0] a, output reg [7:0] y = 0);
  reg [3:0] st, nx; initial begin st = 0; nx = 0; end always @(st) case (st) 0: nx = 4; 4: nx = 5; default: nx = 0; endcase always @(posedge clk) begin st <= nx; y <= st; end
endmodule
module t_gf(input clk, input [7:0] a, output reg [7:0] y = 0);
  reg [3:0] st = 0; reg [3:0] nx = 0; reg q; initial q = 1; always @(st or q) case (st) 0: nx = 4 + q; 4: nx = 5; default: nx = 0; endcase always @(posedge clk) begin st <= nx; y <= st; end
endmodule
