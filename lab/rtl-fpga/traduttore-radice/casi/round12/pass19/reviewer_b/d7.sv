module t_s1(input clk, input [3:0] a, output logic [7:0] y1, e1); function [7:0] f(input [3:0] x); integer c = 0; begin c = c + x; f = c; end endfunction always_ff @(posedge clk) begin y1 <= f(a); end logic [7:0] s; initial s = 0; always_ff @(posedge clk) begin s <= s + a; e1 <= s + a; end endmodule
module t_s2(input clk, input [3:0] a, output logic [7:0] y1, e1); always_ff @(posedge clk) begin : b integer c = 0; c = c + a; y1 <= c; end logic [7:0] s; initial s = 0; always_ff @(posedge clk) begin s <= s + a; e1 <= s + a; end endmodule
module t_s3(input clk, input [3:0] a, output logic [7:0] y1, e1); function static [7:0] f(input [3:0] x); static int c = 0; c = c + x; f = c; endfunction always_ff @(posedge clk) begin y1 <= f(a); end logic [7:0] s; initial s = 0; always_ff @(posedge clk) begin s <= s + a; e1 <= s + a; end endmodule
module t_s4(input clk, input [3:0] a, output logic [7:0] y1, e1); task t(input [3:0] x, output [7:0] o); reg [7:0] c; begin c = c + x; o = c; end endtask always @(posedge clk) begin : q reg [7:0] z; t(a, z); y1 <= z; end logic [7:0] s; initial s = 0; always_ff @(posedge clk) begin s <= s + a; e1 <= s + a; end endmodule
module t_st1(input clk, input [15:0] a, output logic [15:0] y1, e1, y2, e2, output logic [7:0] y3, e3, output [3:0] y4, e4); assign y1 = {<<byte{a}}; assign e1 = {a[7:0], a[15:8]}; typedef logic [3:0] n_t; localparam S = 4; assign y2 = {<<n_t{a}}; assign e2 = {a[3:0], a[7:4], a[11:8], a[15:12]}; always_comb {<<S{y3}} = a[15:8]; assign e3 = {a[11:8], a[15:12]}; assign y4 = {<<2{a[3:0]}}; assign e4 = {a[1:0], a[3:2]}; endmodule
module t_st2(input clk, input [15:0] a, output logic [3:0] y1, e1, y2, e2); always_comb {>>{y1, y2}} = a; assign e1 = a[15:12]; assign e2 = a[11:8]; endmodule
//--
module ks(input [7:0] i, output [7:0] o); assign o = i; endmodule
module t_st3(input clk, input [7:0] a, output [7:0] y1, e1, y2, e2, y3, e3); function automatic [7:0] f(input [7:0] x); return x; endfunction assign y1 = f({<<{a}}); assign e1 = {a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7]}; ks k(.i({<<{a}}), .o(y2)); assign e2 = e1; ks k2(.i({<<{a[3:0]}}), .o(y3)); assign e3 = {a[0], a[1], a[2], a[3], 4'b0}; endmodule
module t_st4(input clk, input [7:0] a, input s, output logic [7:0] y1, e1, output logic [9:0] y2, e2); function automatic [9:0] g(input [7:0] x); return {<<{x}}; endfunction always_comb begin y1 = s ? {<<{a}} : a; e1 = s ? {a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7]} : a; y2 = g(a); e2 = {a[0], a[1], a[2], a[3], a[4], a[5], a[6], a[7], 2'b0}; end endmodule
module t_hw(input clk, input [3:0] a, output [3:0] y1, e1); kh k(clk); always_ff @(posedge clk) k.r <= a; assign y1 = k.o; logic [3:0] t; always_ff @(posedge clk) t <= a; assign e1 = ~t; endmodule
module kh(input clk); logic [3:0] r; wire [3:0] o = ~r; endmodule
module t_gs(input clk, input [7:0] a, output [7:0] y1, e1); logic [1:0] w; assign w = 2'b11; for (genvar g = 0; g < 4; g++) begin : b logic [1:0] w; assign w = a[g*2 +: 2] + g; function automatic [1:0] f(input [1:0] x); return w ^ x; endfunction logic [1:0] o; always_comb o = f(g); assign y1[g*2 +: 2] = o; assign e1[g*2 +: 2] = (a[g*2 +: 2] + 2'(g)) ^ 2'(g); end endmodule
//--
package gv; logic [3:0] cnt; int unsigned lim = 9; function automatic logic [3:0] nx(logic [3:0] c); return c >= lim ? 0 : c + 1; endfunction endpackage
module t_pv(input clk, input rst, output logic [3:0] y1, e1); always_ff @(posedge clk) if (rst) gv::cnt <= 0; else gv::cnt <= gv::nx(gv::cnt); assign y1 = gv::cnt; always_ff @(posedge clk) if (rst) e1 <= 0; else e1 <= e1 >= 9 ? 0 : e1 + 1; endmodule
//--
interface it(input clk); logic [3:0] d; logic v; task automatic snd(input [3:0] x); d <= x; v <= 1; endtask task automatic idle(); v <= 0; endtask modport m(import snd, import idle, input clk); modport s(input d, v, clk); endinterface
module ka(it.m b, input [3:0] a, input g); always_ff @(posedge b.clk) if (g) b.snd(a); else b.idle(); endmodule
module t_im(input clk, input [3:0] a, input g, output logic [3:0] y1, e1, output logic y2, e2); it b(clk); ka k(b, a, g); assign y1 = b.d; assign y2 = b.v; always_ff @(posedge clk) begin e2 <= g; if (g) e1 <= a; end endmodule
//--
module kb(input clk, input [3:0] q, output logic [3:0] s); always_ff @(posedge clk) s <= q; endmodule
module kc(input clk, input [3:0] a); logic [3:0] q; always_ff @(posedge clk) q <= ~a; endmodule
bind kc kb bb(.clk(clk), .q(q), .s());
module t_bd(input clk, input [3:0] a, output [3:0] y1, output logic [3:0] e1); kc k(clk, a); assign y1 = k.bb.s; logic [3:0] t; always_ff @(posedge clk) begin t <= ~a; e1 <= t; end endmodule
module t_lp(input clk, input a, output [63:0] y1, e1, y2, e2, y3, e3); localparam longint B = 1 << 35; localparam [39:0] P = 1 << 35; localparam A = 1 << 35; assign y1 = B; assign e1 = 64'h8_0000_0000; assign y2 = P; assign e2 = 64'h8_0000_0000; assign y3 = A + 'h1_0000_0001; assign e3 = 64'h1_0000_0001; endmodule
module t_byte(input clk, input [7:0] a, output [31:0] y1, e1, y2, e2, y3, e3); byte b; shortint s; byte unsigned u; assign b = a; assign s = {a, a}; assign u = a; assign y1 = b; assign e1 = {{24{a[7]}}, a}; assign y2 = s; assign e2 = {{16{a[7]}}, a, a}; assign y3 = u - b; assign e3 = {24'b0, a} - {24'b0, a}; endmodule
module t_macro(input clk, input [7:0] a, output [7:0] y1, e1);
`define MX(x, y = 3) ((x) > (y) ? (x) : (y))
`define CAT(p) p``_z
 wire [7:0] k_z = a + 1; assign y1 = `MX(a) ^ `CAT(k); assign e1 = (a > 3 ? a : 8'd3) ^ (a + 8'd1); endmodule
