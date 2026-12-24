//// vb1 
module vb1(input clk, input [1:0] a, input [3:0] d, output reg [3:0] q); reg [1:0] m [0:1] = '{2'b01, 2'b10}; always @(posedge clk) m[a[0]] <= d[1:0]; always @(posedge m[0][0]) q <= d; endmodule
//// vb2 
module vb2(input clk, input [1:0] a, input [3:0] d, output reg [3:0] q); reg [1:0] m [0:1]; initial begin m[0] = 1; m[1] = 2; end always @(posedge clk) m[a[0]] <= d[1:0]; always @(posedge m[1][1]) q <= d; endmodule
//// vb3 
module vb3(input clk, input [1:0] a, input [3:0] d, output reg [3:0] q, output reg [3:0] c); reg [1:0] m [0:3] = '{3,2,1,0}; reg [1:0] p = 1; wire w = m[p][0]; always @(posedge clk) begin m[a] <= d[1:0]; p <= d[3:2]; end always @(posedge w) q <= d; always @(negedge w or negedge m[0][1]) c <= ~d; endmodule
//// vb4 
module vb4(input clk, input [1:0] a, input [3:0] d, output reg [3:0] q); reg r = 1; reg s; initial s = 1; reg [2:0] v = 3'b101; always @(posedge clk) begin r <= d[0]; s <= d[1]; v <= v + 1; end always @(posedge r or posedge s) q <= d; reg [3:0] z; always @(posedge v[0] or negedge v[1]) z <= d; endmodule
//// vb5 
module vb5(input clk, input [1:0] a, input [3:0] d, output reg [3:0] q, output reg [3:0] z); reg g = 1; reg [3:0] l; always @(posedge clk) g <= d[0]; always_latch if (g) l = d; always @(posedge l[0]) q <= d; always @(posedge ~l[1]) z <= d; endmodule
//// larr 
module larr(input clk, input [7:0] d, input [2:0] k, output reg [7:0] q, output [7:0] c); function automatic [7:0] f(input [7:0] x, input [2:0] s); logic [1:0] t [0:3]; for (int i=0;i<4;i++) t[i] = x[2*i +: 2] + i; t[s[1:0]] = 3; return {t[s[2:1]], t[0], t[1], t[3]}; endfunction assign c = f(d, k); always @(posedge clk) q <= f(q ^ d, k); endmodule
//// impl 
module impl(input clk, input [3:0] a, b, output reg o, p, output [1:0] c); assign c[0] = (a > 3) -> (b > 5); assign c[1] = (a[0] <-> b[0]) -> |a; always @(posedge clk) begin o <= a <-> b; p <= !(a -> b); end endmodule
//// fsel 
module fsel(input clk, input [1:0] i, input [2:0] j, input [7:0] d, output reg [3:0][7:0] x, output reg [7:0] y); task automatic t(input [7:0] a, output [1:0] z, inout [3:0] w); z = a[1:0] ^ a[3:2]; w = w + a[7:4]; endtask always @(posedge clk) begin t(d, x[i][j[1:0] +: 2], x[~i][3:0]); t(d ^ 8'h3c, y[1:0], y[5:2]); end endmodule
//// pasta 
module pasta(input clk, input [1:0] a, input [3:0] d, output reg [3:0] q, output reg r); reg [3:0] m [0:3]; always @(posedge clk) begin m[a] <= d; q <= $past(m[a]); r <= $changed(m[1]) | $rose(m[2][0]); end endmodule
//// part2d 
module part2d(input clk, input [1:0] a, b, input [3:0] d, input w, output [3:0] q, o); reg [3:0] m [0:3][0:3], n [0:3][0:3]; reg [3:0] v [0:3]; always @(posedge clk) begin m[a][b] <= d; if (w) begin n[b] <= m[a]; v <= n[a]; end else n[a][3] <= d; end assign q = n[a][b]; assign o = v[a]; endmodule
//// part2dn 
module part2dn(input clk, input [1:0] a, b, input [3:0] d, input w, output [3:0] q, o); reg [3:0] m [0:2][0:1], n [0:2][0:1]; reg [3:0] v [0:1]; always @(posedge clk) begin m[a][b[0]] <= d; if (w) begin n[b] <= m[a]; v <= n[a]; end else n[a][1] <= d; end assign q = n[a][b[0]]; assign o = v[a[0]]; endmodule
//// idiv 
module idiv(input clk, input w, input [7:0] d, output reg [7:0] q, r, s); parameter F = 50, B = 7; integer t; initial begin q = F / B; t = -F; r = t / B; s = t % B; end always @(posedge clk) if (w) begin q <= d; r <= r + 1; s <= s ^ d; end endmodule
//// idivv 
module idivv(input clk, input w, input [7:0] d, output reg [7:0] q, r, s); reg [7:0] a = 200, b = 9; initial begin q = a / b; r = a % b; a = 7; s = b / a; end always @(posedge clk) if (w) begin q <= d; r <= r + 1; s <= s ^ d; end endmodule
//// icomb 
module icomb(input clk, input w, input [7:0] d, output reg [7:0] q, output [7:0] o); wire [7:0] k = 8'h3c; reg [7:0] x; initial x = k; assign o = x; always @(posedge clk) if (w) x <= d; else q <= x; endmodule
//// iarrfn 
module iarrfn(input clk, input [2:0] a, output reg [7:0] q); reg [7:0] rom [0:7]; function [7:0] sq(input [7:0] x); sq = x * x; endfunction integer i; initial begin for (i=0;i<8;i=i+1) begin rom[i] = sq(i); if (i > 2) rom[i] = rom[i-1] + rom[i-2]; end end always @(posedge clk) q <= rom[a]; endmodule
//// iwide 
module iwide(input clk, input w, input [127:0] d, output reg [127:0] q); reg [127:0] m [0:1]; initial begin m[0] = {4{32'hdeadbeef}}; m[1] = ~m[0]; q = m[1] >> 5; q[70 +: 9] = 9'h1a5; end always @(posedge clk) begin if (w) m[d[0]] <= d; q <= m[d[1]] ^ (q << 1); end endmodule
