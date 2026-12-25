package pk; int cnt = 0; logic [7:0] sh = 8'h3c; typedef struct packed {logic clk; logic rst_n;} cr_t; typedef enum logic [1:0] {A,B,C} e_t; function automatic logic [7:0] rot(logic [7:0] x, int n); return (x << n) | (x >> (8-n)); endfunction class cl #(int W=8); static function logic [W-1:0] rev(logic [W-1:0] x); for (int i=0;i<W;i++) rev[i] = x[W-1-i]; endfunction endclass endpackage
function automatic logic [7:0] uf(logic [7:0] x); return x ^ 8'h5a; endfunction
logic [7:0] uv = 9;
interface bi(input logic clk); logic [7:0] d, q; logic v; modport m(output d, v, input q); modport s(input d, v, clk, output q); function automatic logic [7:0] pl(input logic [7:0] x); return x + 1; endfunction endinterface
module sl(bi.s b); always_ff @(posedge b.clk) if (b.v) b.q <= b.d; endmodule
module ms(bi.m b, input [7:0] a); assign b.d = a; assign b.v = a[0]; endmodule
module nonansi(clk, a, y); input clk; input [7:0] a; output [7:0] y; reg [7:0] y; always @(posedge clk) y <= a; endmodule
module bn(input clk, input [7:0] q); logic [7:0] s; always_ff @(posedge clk) s <= q; endmodule
module t_s1(input pk::cr_t cr, input [7:0] d, output logic [7:0] q); always_ff @(posedge cr.clk or negedge cr.rst_n) if (!cr.rst_n) q <= 0; else q <= q + d; endmodule
module t_s2(input [3:0] ck, input [7:0] d, output logic [7:0] q [4]); for (genvar g=0;g<4;g++) always_ff @(posedge ck[g]) q[g] <= d + g; endmodule
module t_s3(input clk, input [7:0] d, output logic [7:0] y); always_ff @(posedge clk) begin pk::cnt <= pk::cnt + 1; pk::sh <= pk::rot(pk::sh, 3) ^ d; end assign y = pk::sh + pk::cnt[7:0]; endmodule
module t_s4(input clk, input [7:0] d, output logic [7:0] y); assign y = pk::cl#(8)::rev(d) ^ {5'd0, pk::cl#(3)::rev(d[2:0])}; endmodule
module t_s5(input clk, input [7:0] d, output logic [7:0] y); always_ff @(posedge clk) uv <= uf(uv) + d; assign y = uv; endmodule
module t_s6(input clk, input [7:0] a, output [7:0] y); bi b(clk); sl s(b); ms m(b, a); assign y = b.q; endmodule
module t_s7(input clk, input [7:0] a, output [15:0] y); bi b[2](.clk(clk)); for (genvar g=0;g<2;g++) begin sl s(b[g]); ms m(b[g], a ^ g); assign y[8*g+:8] = b[g].q; end endmodule
module t_s8(input clk, input [7:0] d, output [7:0] y); nonansi u(clk, d, y); endmodule
module t_s10(input clk, input [7:0] a, b, output [7:0] y, z, output o); and g[7:0](y, a, b); xnor h[7:0](z, a, b[0]); nor (o, a[0], a[1], b[2]); endmodule
module t_s11(input clk, input [7:0] d, output logic [7:0] y); always @(edge clk) y <= d + y; endmodule
module t_s12(input clk, input [7:0] d, output [7:0] y); logic [7:0] p, n; always_ff @(posedge clk) p <= d; always_ff @(negedge clk) n <= d; assign y = clk ? p : n; endmodule
module t_s13(input clk, input en, input [7:0] d, output logic [7:0] y); always_ff @(posedge clk iff en) y <= d; endmodule
module t_s14(input clk, input en, input [7:0] d, output logic [7:0] y); specify (d => y) = 3; endspecify assign impl = d[0] & en; always @(posedge clk) if (impl) y <= d; endmodule
module t_s15(input clk, input [7:0] d, output logic [7:0] y); always_ff @(posedge clk) begin static int n = 3; automatic int k = n + 1; n = k + d[1:0]; y <= n; end endmodule
module t_s16(input clk, input [7:0] d, output logic [7:0] y); pk::e_t s; always_ff @(posedge clk) if (d[0]) s <= s.next(); else if (d[1]) s <= pk::e_t'(d[3:2]); assign y = {s == s.last(), s.num(), s}; endmodule
module t_s17(input clk, input inv, input [7:0] d, output logic [7:0] y); wire c = clk ^ inv; always_ff @(posedge c) y <= y + d; endmodule
module t_s18(input clk, input [7:0] d, output logic [7:0] y); bn u(clk, d); always_ff @(posedge clk) y <= u.s; endmodule
module t_s19(input clk, input [130:0] d, output logic [7:0] y); always_comb casez (d) {1'b1, 130'b?}: y = 1; {2'b01, 65'b?, 64'h123456789abcdef0}: y = 2; 131'h5: y = 3; default: y = d[70 +: 8]; endcase endmodule
module t_s20(input clk, input [7:0] d, output logic [7:0] y); let mx(a, b) = a > b ? a : b; always_ff @(posedge clk) y <= mx(d, y) - 1; endmodule
module t_s21(input clk, input [7:0] d, output logic [7:0] \y[0] , output logic [7:0] \a.b ); always_ff @(posedge clk) begin \y[0] <= d; \a.b <= \y[0] ; end endmodule
module t_s22(input clk, input [7:0] d, output logic [7:0] y, z); struct packed {logic [3:0] a; union packed {logic [3:0] n; struct packed {logic [1:0] h, l;} p;} u;} s; always_ff @(posedge clk) begin s.a <= d; s.u.p.h <= d[7:6]; end always_comb begin y = s; z = {s.u.n, s.a}; end endmodule
module t_s23(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] m [2][3]; always_ff @(posedge clk) begin m[0] <= '{d, m[0][0], m[0][1]}; m[1] <= m[0]; end assign y = m[1][2]; endmodule
module t_s24(input clk, input [7:0] d, output logic [7:0] y); shortint s; byte b; integer i; longint l; always_ff @(posedge clk) begin s <= s + $signed(d); b <= s >>> 2; i <= b * s; l <= i * l + 1; end assign y = l[40:33] ^ i[23:16]; endmodule
module t_s25(input clk, input [7:0] d, output logic [7:0] y); logic [7:0] q[4]; always_ff @(posedge clk) begin q[0:1] <= '{d, q[0]}; q[2:3] <= q[1:2]; end assign y = q[3]; endmodule
