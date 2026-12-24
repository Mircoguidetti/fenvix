//// exprinc 
module exprinc(input clk, input [7:0] d, output reg [7:0] q, output reg [7:0] n); int i; logic [7:0] x; always_ff @(posedge clk) begin x = d; q <= x++ + x; n <= x; i = 0; if ((x = d ^ 8'h5a) > 100) q <= x; end endmodule
//// exprcall 
module exprcall(input clk, input [7:0] d, input s, output reg [7:0] q, output [7:0] c); function automatic [7:0] f(input [7:0] a); logic [7:0] t; t = a; if (a[0]) t = t + 3; else t = t ^ 8'h11; return t; endfunction always @(posedge clk) q <= s ? f(d) : f(q) + f(d ^ q); assign c = s && f(d) > 5 ? f(q) : d; endmodule
//// condarr 
module condarr(input clk, input s, input [7:0] a [0:3], b [0:3], output reg [7:0] q [0:3], output [7:0] c [0:3]); always @(posedge clk) q <= s ? a : b; assign c = s ? b : q; endmodule
//// condarr2 
module condarr2(input clk, input s, input [1:0] k, input [7:0] a, output reg [7:0] o); reg [7:0] m [0:3], n [0:3]; always @(posedge clk) begin if (s) m <= n; else n <= '{a, m[0], m[1], m[2]}; o <= m[k]; end initial begin m = '{1,2,3,4}; n = '{default: 8'h77}; end endmodule
//// arrlit 
module arrlit(input clk, input rst, input [1:0] k, input [7:0] a, output [7:0] o); reg [7:0] m [4]; always @(posedge clk) if (rst) m <= '{8'h1, 8'h2, a, ~a}; else m[k] <= a; assign o = m[k]; endmodule
//// arrlit2d 
module arrlit2d(input clk, input rst, input [1:0] k, input j, input [7:0] a, output [7:0] o); reg [7:0] m [2][4]; always @(posedge clk) if (rst) m <= '{'{8'h1, 8'h2, a, ~a}, '{default: 8'h9}}; else m[j][k] <= a; assign o = m[~j][k]; endmodule
//// parmarr 
module parmarr(input clk, input [1:0] k, input j, input [7:0] a, output reg [7:0] o); localparam logic [7:0] T [4] = '{8'h1, 8'h22, 8'h33, 8'hf4}; localparam logic [7:0] U [2][2] = '{'{8'h1, 8'h2}, '{8'h3, 8'h4}}; reg [7:0] m [4] = T; always @(posedge clk) begin o <= T[k] ^ U[j][k[0]] ^ m[k]; m[k] <= a; end endmodule
//// swaparr 
module swaparr(input clk, input s, input [7:0] a, output [7:0] o); reg [7:0] m [2] = '{8'h5, 8'h6}; always @(posedge clk) if (s) begin m[0] <= m[1]; m[1] <= m[0]; end else m[1] <= a; assign o = m[0]; endmodule
//// whilel 
module whilel(input clk, input [3:0] n, input [15:0] d, output reg [4:0] c, output reg [15:0] x); integer i; always @* begin i = 0; c = 0; while (i < 16 && d[i]) begin c = c + 1; i = i + 1; end end always @* begin x = d; for (int j = 0; j < 16; j++) begin if (j >= n) break; x = x ^ (x >> 1); end end endmodule
//// dow 
module dow(input clk, input [7:0] d, output reg [3:0] c); int i; always_comb begin i = 0; c = 0; do begin c += d[i]; i++; end while (i < 8); end endmodule
//// contl 
module contl(input [7:0] d, input [7:0] m, output reg [3:0] c, output reg f); always_comb begin c = 0; f = 0; for (int i = 0; i < 8; i++) begin if (m[i]) continue; if (d[i] && c == 3) begin f = 1; break; end c += d[i]; end end endmodule
//// concl 
module concl(input clk, input [15:0] d, input [1:0] k, input s, output reg [7:0] a, output reg [7:0] b, output reg [3:0] q [0:3], output reg c); always @(posedge clk) begin {a, b[3:0], c} <= d[12:0]; {q[k], b[7:4]} <= d[15:8]; if (s) {q[0][1:0], q[1][3:2]} <= d[3:0]; end endmodule
//// conclv 
module conclv(input clk, input [15:0] d, input [1:0] k, input [2:0] j, output reg [7:0] a, output reg [7:0] b, output reg [3:0] q [0:3]); reg t; always @(posedge clk) begin {t, a[j]} = d[1:0] + d[3:2]; {q[k][j[1:0]], b[j +: 2]} <= {t, d[9:8]}; end endmodule
//// nest3 
module nest3(input clk, input [1:0] a, b, input [2:0] c, input [7:0] d, input [2:0] w, output reg [3:0][3:0][7:0] m, output [7:0] o); always @(posedge clk) begin m[a][b][c] <= d[0]; if (w[0]) m[b][a][c[1:0] +: 4] <= d[7:4]; if (w[1]) m[a][1] <= d; if (w[2]) m[2][b][5:2] <= d; end assign o = m[a][b]; endmodule
//// nest4 
module nest4(input clk, input [1:0] a, b, input [2:0] c, input [7:0] d, input [2:0] w, output [31:0] o); reg [3:0][3:0][7:0] m [0:3]; always @(posedge clk) begin m[a][b][c[1:0]][c] <= d[0]; if (w[0]) m[b][a][c[2:1]][c[1:0] +: 4] <= d[7:4]; if (w[1]) m[a][1] <= {d,d,d,d}; if (w[2]) m[2][b][3][5:2] <= d; end assign o = m[a][b]; endmodule
//// strst 
module strst(input clk, input [1:0] k, input [2:0] c, input [7:0] d, input w, output [15:0] o); typedef struct packed { logic [1:0][3:0] x; logic [7:0] y; } s_t; s_t [3:0] r; s_t m [0:3]; always @(posedge clk) begin r[k].x[c[0]][c[2:1]] <= d[0]; r[k].y[c] <= d[1]; if (w) begin m[k].x[c[0]] <= d; m[c[1:0]].y[c +: 1] <= d; end end assign o = r[c[1:0]] ^ m[k]; endmodule
//// recur 
module recur(input [7:0] d, output [3:0] o, output [15:0] f); function automatic [3:0] cnt(input [7:0] x); return x == 0 ? 0 : x[0] + cnt(x >> 1); endfunction function automatic int fac(input int n); if (n <= 1) return 1; else return n * fac(n - 1); endfunction assign o = 4'(fac(3)); localparam F = fac(7); assign f = F ^ d; endmodule
//// funcout 
module funcout(input clk, input [7:0] a, b, output reg [7:0] s, output reg c, output reg [7:0] m); function automatic logic add(input [7:0] x, y, output [7:0] z); {add, z} = x + y; endfunction always @(posedge clk) begin c <= add(a, b, s); void'(add(a, 8'h1, m)); end endmodule
//// taskm 
module taskm(input clk, input [1:0] k, input [7:0] a, output reg [7:0] o); reg [7:0] m [0:3]; task wr(input [1:0] i, input [7:0] v); m[i] <= v; endtask task automatic rd(input [1:0] i, output [7:0] v); v = m[i]; endtask reg [7:0] t; always @(posedge clk) begin wr(k, a); wr(k + 1, a ^ 1); rd(k, t); o <= t; end endmodule
