//--- fexp
module t(input clk, input [3:0] a, input signed [3:0] s, output [7:0] x, y, z, output [15:0] w); assign x = a ** 2 + s ** 2; assign y = s ** 3; assign z = (a + 1) ** 2 >> 1; assign w = 3 ** a[2:0]; endmodule
//--- senl
module t(input clk, input [3:0] a, b, input s, output reg [3:0] y, z); always @(a, b, s) if (s) y = a; else y = b; always @(posedge s or a) z = a; endmodule
//--- nbac
module t(input clk, input [3:0] a, b, output reg [3:0] y, output reg [3:0] q); always @(posedge clk) q <= a; always @* y <= q ^ b; endmodule
//--- nbac2
module t(input clk, input [3:0] a, b, output reg [3:0] y, output reg [3:0] q, output reg [3:0] n); reg [3:0] r; always @(posedge clk) begin q <= a; r <= y; end always @* begin y <= q ^ b; if (b[0]) y <= 3; end always @(posedge clk) n = r; endmodule
//--- lcar
module t(input clk, input [3:0] a, b, output reg [3:0] y, output reg c, output reg [7:0] d); always @(posedge clk) begin {c, y} <= a + b; {d[7:4], d[1:0]} <= a * b; d[3:2] <= a - b; end endmodule
//--- lpart
module t(input clk, input [7:0] a, input [2:0] i, output reg [7:0] y, z); always @(posedge clk) begin y[i] <= a[0]; y[7:6] <= a[2:1]; z[a[1:0]*2 +: 2] <= a[7:6]; end endmodule
//--- mswp
module t(input clk, input [3:0] a, input l, output reg [3:0] x, y); always @(posedge clk) if (l) begin x <= a; y <= ~a; end else begin x <= y; y <= x; end endmodule
//--- bitrev
module t(input clk, input [7:0] a, output [7:0] y, output [0:7] z); genvar i; for (i=0;i<8;i=i+1) assign y[i] = a[7-i]; assign z[0:3] = a[3:0]; assign z[4:7] = {a[4],a[5],a[6],a[7]}; endmodule
//--- fnglob
module t(input clk, input [3:0] a, b, output [3:0] y, output reg [3:0] z); function [3:0] f(input [3:0] k); f = k + b; endfunction assign y = f(a); always @(a) z = f(a); endmodule
//--- fnout
module t(input clk, input [3:0] a, b, output reg [4:0] y, output reg [3:0] q); function automatic [3:0] f(input [3:0] k, output [4:0] o); o = k + 1; return k ^ 5; endfunction always @* begin q = f(a, y); end endmodule
//--- icas
module t(input clk, input [2:0] s, input [7:0] a, output reg y); always @* case (s) 0,1,2: y = a[s]; 3'd3: y = ^a; 4,5: y = a[7-s]; default y = 1; endcase endmodule
//--- init1
module t(input clk, input [3:0] a, output reg [3:0] y, output [3:0] z); reg [3:0] c = 4'd7; initial y = 4'hA; always @(posedge clk) begin c <= c - 1; if (c == 0) y <= a; end assign z = c; endmodule
//--- rstinit
module t(input clk, input rst_n, input [3:0] a, output reg [3:0] y); reg r1 = 0, r2 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) {r2, r1} <= 0; else {r2, r1} <= {r1, 1'b1}; always @(posedge clk or negedge r2) if (!r2) y <= 4'd9; else y <= y + a; endmodule
//--- rstinit2
module t(input clk, input [3:0] a, output reg [3:0] y); reg [2:0] c = 0; wire rst = ~&c; always @(posedge clk) if (rst) c <= c + 1; always @(posedge clk or posedge rst) if (rst) y <= 4'd9; else y <= y + a; endmodule
//--- rstinit3
module t(input clk, input [3:0] a, output reg [3:0] y); reg [2:0] c = 0; reg rst = 1; always @(posedge clk) begin c <= c + 1; if (&c) rst <= 0; end always @(posedge clk or posedge rst) if (rst) y <= 4'd9; else y <= y + a; endmodule
//--- rstinit4
module t(input clk, input [3:0] a, output reg [3:0] y); reg [2:0] c; initial c = 0; wire rst_n = c[2]; always @(posedge clk) if (!rst_n) c <= c + 1; always @(posedge clk or negedge rst_n) if (!rst_n) y <= 4'd9; else y <= y + a; endmodule
