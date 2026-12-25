module t_tri(input a, b, e1, e2, output y, output [3:0] z); 
wire w; bufif1 (w, a, e1); bufif0 (w, b, e2); assign y = w; tri1 p; assign p = e1 ? a : 1'bz; assign z[0] = p; tri0 q; assign q = e2 ? b : 1'bz; assign z[1] = q; pullup(z[2]); supply1 v; assign z[3] = v ^ a; endmodule
module t_teq(input a, e, output y, z); 
wire w = e ? a : 1'bz; assign y = w === 1'bz; assign z = w === 1'b1; endmodule
module t_type(input clk, input signed [11:0] a, input [4:0] b, output logic signed [12:0] q, output logic [31:0] r); //CLK clk=2
var type(a + b) x; typedef type(a) t_t; t_t y; let mx(p, q) = p > q ? p : q; always_comb begin x = a + b; y = t_t'(b); end always_ff @(posedge clk) begin q <= mx(x, y); r <= $bits(x) + $size(y) + $left(a) + $high(b) + mx(a, 12'(b)); end endmodule
module chk(input clk, input [7:0] v, output logic [7:0] c); always_ff @(posedge clk) if (v[0]) c <= c + 1; endmodule
module core(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] st; wire [7:0] cc; always_ff @(posedge clk) begin st <= d ^ cc; q <= st; end endmodule
bind core chk ck(.clk(clk), .v(st), .c(cc));
module t_bind(input clk, input [7:0] d, output [7:0] q, r); //CLK clk=2
core a(clk, d, q); core b(clk, ~d, r); endmodule
module t_alias(input clk, input [15:0] d, output logic [15:0] q); //CLK clk=2
wire [15:0] w; wire [7:0] l, h; alias w = {h, l}; assign w = d; always_ff @(posedge clk) q <= {l, h}; endmodule
module t_longint(input clk, input [63:0] a, input signed [31:0] b, output longint q, output longint unsigned r, output shortint s, output byte t, output bit [2:0] u); //CLK clk=2
always_ff @(posedge clk) begin q <= $signed(a) / (b | 1); r <= a % (b | 3); s <= shortint'(a) * b; t <= byte'(a) >>> b[2:0]; u <= a[2:0] - 3'sd1 < 0 ? 1 : b >>> 29; end endmodule
module t_foreach(input clk, input [3:0][1:0][7:0] a, output logic [7:0] s, x, output logic [15:0] mx); //CLK clk=2
logic [7:0] m [2:1][0:2]; always_ff @(posedge clk) begin automatic logic [7:0] t = 0; foreach (a[i,j]) t += a[i][j]; s <= t; foreach (m[i,j]) m[i][j] <= a[i][j[0]] + j; x <= 0; foreach (m[i,j]) if (m[i][j] > 200) x <= m[i][j]; mx <= '0; foreach (a[i]) if (a[i] > a[0]) mx <= a[i]; end endmodule
module t_wait(input clk, input [7:0] d, output logic [7:0] q); //CLK clk=2
always @(posedge clk) begin q <= #1 d; end endmodule
module t_func(input clk, input [7:0] a, b, output logic [7:0] q, r, output logic c); //CLK clk=2
function automatic void ad(input [7:0] x, y, output [7:0] s, output co, inout [7:0] ac); {co, s} = x + y; ac = ac ^ s; endfunction
task tk(input [7:0] x, output [7:0] y); begin y = x; if (x[0]) disable tk; y = ~x; end endtask
always_ff @(posedge clk) begin automatic logic [7:0] s; automatic logic o; automatic logic [7:0] z = r; ad(a, b, s, o, z); q <= s; c <= o; r <= z; end
logic [7:0] u; always_comb tk(a, u); endmodule
module t_prio(input clk, input [15:0] r, output logic [3:0] g, output logic v, output logic [15:0] oh); //CLK clk=2
always_comb begin g = 'x; v = 1'b0; for (int i = 15; i >= 0; i--) if (r[i]) begin g = i; v = 1; end end always_ff @(posedge clk) oh <= r & (~r + 1); endmodule
module t_unsz(input clk, input [39:0] a, output logic [39:0] q, r, output logic [70:0] s); //CLK clk=2
always_ff @(posedge clk) begin q <= a + 'hFFFFFFFF; r <= ~0 ^ a; s <= {a, 31'b0} + -1; end endmodule
module t_gatearr(input [3:0] a, b, input c, output [3:0] y, z, output [3:0] s, output co); 
nand g[3:0](y, a, b); xor h[3:0](z, a, {4{c}}); wire [4:0] k; assign k[0] = c; fa f[3:0](a, b, k[3:0], s, k[4:1]); assign co = k[4]; endmodule
module fa(input a, b, c, output s, o); wire x, y, z; xor(x, a, b); xor(s, x, c); and(y, a, b); and(z, x, c); or(o, y, z); endmodule
module t_pkgp #(parameter type T = logic [5:0], parameter T INIT [3] = '{1, 2, 3})(input clk, input T d, input [1:0] i, output T q); //CLK clk=2
T m[3]; initial m = INIT; always_ff @(posedge clk) begin if (i < 3) m[i] <= d; q <= m[(i + 1) % 3]; end endmodule
module t_patt(input clk, input [7:0] d, output logic [31:0] q, output logic [7:0] y); //CLK clk=2
typedef struct packed {logic [7:0] a; logic [3:0][3:0] b; logic [7:0] c;} s_t; s_t s; logic [7:0] ar[0:3]; always_ff @(posedge clk) begin s <= '{b: '{2: d[3:0], default: 4'h5}, a: d, default: '1}; ar <= '{3: d, 0: s.a, default: 8'h11}; end assign q = s; always_comb begin y = 0; foreach (ar[k]) y ^= ar[k]; end endmodule
module t_sel3(input clk, input [2:0][3:0][4:0] a, input [1:0] i, j, input [2:0] k, output logic [4:0] q, output logic [9:0] r, output logic [2:0][3:0][4:0] w); //CLK clk=2
always_ff @(posedge clk) begin q <= a[i][j]; r <= a[1][j[0] +: 2]; w[i][j][k] <= a[0][0][0]; w[2][i[0] +: 2] <= a[1][2:1]; end endmodule
module t_case1(input clk, input [7:0] s, output logic [3:0] q, p); //CLK clk=2
always_ff @(posedge clk) begin case (1'b1) s[0]: q <= 1; s[1] & s[2]: q <= 2; |s[7:3]: q <= 3; default: q <= 0; endcase casex (s) 8'b1xxx_0101: p <= 1; 8'b?1?1_x0z1: p <= 2; 8'bxxxx_xxx1: p <= 3; endcase end endmodule
