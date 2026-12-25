//--- cls
virtual class C #(parameter W=4); static function automatic [W-1:0] g(input [W-1:0] b); return b ^ (b >> 1); endfunction static function int cnt(input [W-1:0] b); cnt = 0; foreach (b[i]) cnt += b[i]; endfunction endclass
module t(input clk, input [7:0] a, output [7:0] o, output [3:0] p, output [31:0] q); assign o = C#(8)::g(a); assign p = C#(4)::g(a[3:0]); assign q = C#(8)::cnt(a); endmodule
//--- ptype
module f #(parameter type T = logic [3:0], parameter int D = 2)(input clk, input T d, output T q); T r [D]; always_ff @(posedge clk) begin r[0] <= d; for (int i=1;i<D;i++) r[i] <= r[i-1]; end assign q = r[D-1]; endmodule
module t(input clk, input [7:0] a, input signed [5:0] s, output [7:0] o, output [9:0] p); typedef struct packed {logic v; logic [6:0] d;} v_t; f #(.T(v_t), .D(3)) x(clk, a, o); f #(.T(logic signed [5:0])) y(clk, s, p); endmodule
//--- enm
typedef enum logic [1:0] {A,B,C} e_t; module t(input clk, input [1:0] a, output e_t o, output logic [1:0] p, output [31:0] n); e_t s; always_ff @(posedge clk) if (a[0]) s <= s.next(); else if (a[1]) s <= s.prev(2); assign o = s; assign p = s.last(); assign n = s.num(); endmodule
//--- lett
module t(input clk, input [7:0] a, b, output [7:0] o); let mx(x,y) = x > y ? x : y; assign o = mx(a,b) + mx(b, 8'd9); endmodule
//--- bnd
module chk(input clk, input [7:0] a, output logic [7:0] z); always_ff @(posedge clk) z <= a; endmodule module m(input clk, input [7:0] a, output [7:0] o); wire [7:0] zz; assign o = a + 1; endmodule bind m chk c(.clk, .a, .z(zz)); module t(input clk, input [7:0] a, output [7:0] o); m u(.*); endmodule
//--- sizes
module t(input clk, input [3:0][5:0] a, output [31:0] o, p, q); logic [7:2] m [3:9]; assign o = $bits(a) + $size(a) * 3 + $size(a, 2); assign p = $left(m) + $right(m) * 16 + $low(m,2) * 256 + $high(m,2)*4096; assign q = $bits(m) + $dimensions(m) + $increment(a); endmodule
//--- usst
module t(input clk, input [7:0] a, output logic [7:0] o); struct {logic [7:0] x; logic [3:0] y;} s; always_ff @(posedge clk) begin s.x <= a; s.y <= a[3:0]; end assign o = s.x + s.y; endmodule
//--- dowh
module t(input clk, input [7:0] a, output logic [7:0] o); always_comb begin int i; i = 0; o = a; do begin o = o + i; i++; end while (i < 5); end endmodule
//--- cont
module t(input clk, input [7:0] a, output logic [7:0] o); always_comb begin o = 0; for (int i=0;i<8;i++) begin if (i==3) continue; if (a[i]) o = o + 1; end end endmodule
//--- cfn
module t(input clk, input [7:0] a, output logic [7:0] o); function automatic int f(input int n); int r; r = 1; while (r * r < n) r++; return r; endfunction localparam K = f(50); logic [K-1:0] s; always_ff @(posedge clk) s <= {s, ^a}; assign o = s; endmodule
//--- tabf
module t(input clk, input [3:0] a, output logic [7:0] o); typedef logic [7:0] tb_t [16]; function automatic tb_t mk(); for (int i=0;i<16;i++) mk[i] = i*i; endfunction localparam tb_t T = mk(); assign o = T[a]; endmodule
//--- fe
module t(input clk, input [2:0][7:0] a, output logic [7:0] o, output logic [23:0] p); logic [7:0] m [3]; always_comb begin o = 0; foreach (a[i]) begin o ^= a[i]; m[i] = a[i] + i; end foreach (a[i,j]) p[23-(i*8+j)] = a[i][j]; end endmodule
//--- asn
module t(input clk, input [7:0] a, input rst, output logic [7:0] o); always_ff @(posedge clk) if (rst) o <= 0; else o <= a; assert property (@(posedge clk) disable iff (rst) a[0] |=> o[0]); cover property (@(posedge clk) a == 3); endmodule
//--- port1995
module t(clk, a, b, o); input clk; input [3:0] a; input signed [3:0] b; output [5:0] o; reg [5:0] o; wire clk; always @(posedge clk) o <= a + b; endmodule
//--- gprim
module t(input clk, input a, b, c, output o, p, q, r); wire w, v; nand #1 g1(w, a, b); not (v, c); or g3(o, w, v, a); xnor (p, a, b, c); bufif1 (q, a, b); and g[1:0]({r, r2}, {a,b}, c); wire r2; endmodule
//--- arrpt
module m(input [7:0] a [4], input [1:0] i, output [7:0] o [2]); assign o[0] = a[i]; assign o[1] = a[3-i]; endmodule module t(input clk, input [31:0] d, input [1:0] i, output [7:0] x, y); wire [7:0] a [4]; wire [7:0] o [2]; assign a = '{d[7:0], d[15:8], d[23:16], d[31:24]}; m u(a, i, o); assign x = o[0]; assign y = o[1]; endmodule
//--- arrsl
module t(input clk, input [7:0] d, output logic [7:0] o); logic [7:0] s [0:3]; always_ff @(posedge clk) begin s[1:3] <= s[0:2]; s[0] <= d; end assign o = s[3]; endmodule
//--- recm
module r #(parameter N=8)(input [N-1:0] a, output o); generate if (N==1) assign o = a; else begin wire x,y; r #(N/2) l(a[N/2-1:0], x); r #(N-N/2) h(a[N-1:N/2], y); assign o = x ^ y; end endgenerate endmodule module t(input clk, input [12:0] a, output o); r #(13) u(a,o); endmodule
//--- hier
module c(input clk, input e); reg [3:0] n; always @(posedge clk) if (e) n <= n + 1; endmodule module t(input clk, input e, output [3:0] o); c u(clk, e); assign o = u.n; endmodule
//--- dff2
module t(input clk, input d, input rn, sn, output reg q); always @(posedge clk or negedge rn or negedge sn) if (!rn) q <= 0; else if (!sn) q <= 1; else q <= d; endmodule
