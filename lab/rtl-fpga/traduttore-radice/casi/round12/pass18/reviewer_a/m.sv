module t_w1(input clk, input [7:0] a, output [7:0] y); logic [7:0] m [6]; wire [2:0] n = 7; always_ff @(posedge clk) m[a[1:0]] <= a; assign y = m[n]; endmodule
module t_w2(input clk, input [7:0] a, output [7:0] y); logic [7:0] m [6]; wire [2:0] n = 7; always_ff @(posedge clk) begin m[n] <= a; m[a[1:0]] <= a; end assign y = m[0] ^ m[5]; endmodule
module t_w3(input clk, input [7:0] a, output [15:0] y, z); wire [4:0] n = 20; wire [15:0] k = 16'hffff; assign y = k << n; assign z = {8'd0, a} >> n; endmodule
module t_w4(input clk, input [7:0] a, output [31:0] y, z, w); wire signed [31:0] b = -7, c = 2; assign y = b / c; assign z = b % c; assign w = b >>> c; endmodule
module t_w5(input clk, input [7:0] a, output [31:0] y, z, w, x); wire signed [7:0] b = 2, c = -1, d = -1, e = 3; assign y = b ** c; assign z = d ** c; assign w = d ** e; assign x = c ** a; endmodule
module t_w6(input clk, input [7:0] a, output [95:0] y, z); wire signed [95:0] b = 96'sh800000000000000000000000, c = -1; assign y = b / c; assign z = b % c; endmodule
module t_w7(input clk, input [7:0] a, output [63:0] y, z); wire signed [63:0] b = 64'sh8000000000000000, c = -1; assign y = b % c; assign z = $signed(b) / c; endmodule
module t_w8(input clk, input [7:0] a, output [7:0] y, z, w); wire [7:0] b = 0; assign y = $clog2(b); assign z = $clog2(b - 1); assign w = $countones(b - 1) + $onehot0(b); endmodule
module t_w9(input clk, input [7:0] a, output [7:0] y); logic [7:0] m [6][3]; wire [2:0] n = 6; always_ff @(posedge clk) m[a[1:0]][a[3:2] % 3] <= a; assign y = m[n][1] ^ m[1][3]; endmodule
module t_wa(input clk, input [7:0] a, output [7:0] y, z); logic [47:0] v; wire [5:0] n = 44; assign v = {6{a}}; assign y = v[n +: 8]; assign z = v[n + 6'd2 -: 8]; endmodule
module t_wb(input clk, input [7:0] a, output [7:0] y); logic [47:0] v; wire [5:0] n = 60; always_ff @(posedge clk) begin v[n +: 8] <= a; v[7:0] <= a; end assign y = v[7:0] ^ v[47:40]; endmodule
module t_wc(input clk, input [7:0] a, output [7:0] y); wire [2:0] n = 5; wire [4:0] v = 5'h1f; assign y = {a[6:0], v[n]}; endmodule
module t_wd(input clk, input [7:0] a, output [7:0] y); wire [2:0] n = 5; assign y = a[4:0] >> n | {7'd0, a[n + 3'd4]}; endmodule
module t_we(input clk, input [7:0] a, output [7:0] y, z); localparam [39:0] T = 40'hf123456789; wire [5:0] n = 38; assign y = T[n +: 4]; localparam [7:0] R [3] = '{1,2,3}; wire [1:0] k = 3; assign z = R[k] + a; endmodule
module t_wf(input clk, input [7:0] a, output [7:0] y, z); wire [31:0] s = 32'd33; wire [63:0] t = 64'h1_0000_0001; assign y = a << s; assign z = a << t; endmodule
module t_wg(input clk, input [7:0] a, output [7:0] y, z); wire signed [7:0] s = -128; assign y = -s; assign z = s / 8'sd1 - (s * s >> 7); endmodule
module t_wh(input clk, input [7:0] a, output [31:0] y, z, w); wire [15:0] n = 0; assign y = a / n; assign z = (a % n) + 1; assign w = 16'd7 / n | 16'd4; endmodule
module t_wi(input clk, input [7:0] a, output [31:0] y); logic [31:0] n; initial n = 0; assign y = 32'd100 / n + 3; endmodule
module t_wj(input clk, input [7:0] a, output [31:0] y); logic [31:0] n = 0; always_ff @(posedge clk) n <= n; assign y = 32'd100 / n + 3; endmodule
module t_wk(input clk, input [7:0] a, output [31:0] y); function [31:0] f(input [31:0] x, d); f = x / d + 3; endfunction assign y = f(100, 0) + f(a, 0); endmodule
module t_wl(input clk, input [7:0] a, output [31:0] y); wire [31:0] n = 0; logic [31:0] r; always_ff @(posedge clk) begin if (n == 0) r <= 100 % n + 5; else r <= a; end assign y = r; endmodule
module t_wm(input clk, input [7:0] a, output [31:0] y); wire signed [31:0] n = 0, m = 5; assign y = ~(m / n) ; endmodule
module t_wn(input clk, input [7:0] a, output [95:0] y); wire [95:0] n = 0, m = 5; assign y = m / n + 7; endmodule
module t_wo(input clk, input [7:0] a, output [3:0] y); wire [7:0] n = 0, m = 5; assign y = {m / n > 0, m / n == 0, !(m % n), 1'b1}; endmodule
module t_wp(input clk, input [7:0] a, output [7:0] y); wire [7:0] n = 0, m = 5; assign y = (m / n == 0) ? a : ~a; endmodule
