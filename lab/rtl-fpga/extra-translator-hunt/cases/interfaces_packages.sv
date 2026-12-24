//@ if_modport - clk=2
interface bus_if #(parameter W = 4)(input logic clk); logic [W-1:0] d; logic v, r; modport m(output d, v, input r, clk); modport s(input d, v, clk, output r); function automatic logic fire(); return v & r; endfunction endinterface
module prod(bus_if.m b, input [7:0] x); assign b.d = x[7:0] ^ 8'(b.r); assign b.v = x[0] | x[3]; endmodule
module cons(bus_if.s b, input go, output logic [7:0] q); assign b.r = go; always_ff @(posedge b.clk) if (b.v & b.r) q <= q + b.d; endmodule
module if_modport(input clk, input [7:0] x, input go, output [7:0] q, output f); bus_if #(8) b(clk); prod p(b, x); cons c(b, go, q); assign f = b.fire(); endmodule
//@ if_array - clk=2
interface sif; logic [3:0] a; logic [3:0] b; modport i(input a, output b); endinterface
module leaf(sif.i s, input clk); always_ff @(posedge clk) s.b <= s.a + s.b; endmodule
module if_array(input clk, input [2:0][3:0] a, output [2:0][3:0] b); sif s [2:0](); genvar i; generate for (i = 0; i < 3; i++) begin : g assign s[i].a = a[i]; leaf l(s[i], clk); assign b[i] = s[i].b; end endgenerate endmodule
//@ if_array_inst - clk=2
interface sif2; logic [3:0] a; logic [3:0] b; endinterface
module leaf2(sif2 s, input clk, input [3:0] k); always_ff @(posedge clk) s.b <= s.a ^ k; endmodule
module if_array_inst(input clk, input [7:0] a, k, output [7:0] b); sif2 s [0:1](); assign s[0].a = a[3:0]; assign s[1].a = a[7:4]; leaf2 l [0:1](.s(s), .clk(clk), .k(k)); assign b = {s[1].b, s[0].b}; endmodule
//@ if_nested - clk=2
interface inn; logic [3:0] x; endinterface
interface outr; inn a(); inn b(); logic s; wire [3:0] m = s ? a.x : b.x; endinterface
module if_nested(input clk, input s, input [3:0] p, q, output logic [3:0] o); outr u(); assign u.a.x = p; assign u.b.x = q; assign u.s = s; always_ff @(posedge clk) o <= u.m + o; endmodule
//@ if_task - clk=2
interface tif(input clk); logic [7:0] q; logic [1:0] n; task put(input [7:0] v); q <= v; n <= n + 1; endtask function automatic [7:0] peek(input logic i); return i ? ~q : q; endfunction endinterface
module drv(tif t, input [7:0] v, input e); always_ff @(posedge t.clk) if (e) t.put(v); endmodule
module if_task(input clk, input [7:0] v, input e, i, output [7:0] o, output [1:0] n); tif t(clk); drv d(t, v, e); assign o = t.peek(i); assign n = t.n; endmodule
//@ if_param_type - clk=2
interface pif #(parameter type T = logic [1:0]); T d; localparam int W = $bits(T); endinterface
module puse(pif p, output [7:0] w, output logic [15:0] o); assign w = p.W; assign o = 16'(p.d) + 1; endmodule
module if_param_type(input clk, input [8:0] a, output [7:0] w, w2, output [15:0] o, o2); pif #(.T(logic signed [8:0])) p(); pif q(); assign p.d = a; assign q.d = a[4:3]; puse u(p, w, o); puse v(q, w2, o2); endmodule
//@ pk_import - clk=2
package pa; localparam int N = 3; typedef enum logic [1:0] {IDLE, RUN = 2, END} st; function automatic logic [7:0] f(input logic [7:0] x); return x * N; endfunction logic [3:0] shared_unused = 4'd6; endpackage
package pb; import pa::*; export pa::*; localparam int M = N + 4; endpackage
module pk_import(input clk, input [7:0] x, output logic [7:0] y, output logic [1:0] s); import pb::*; pa::st q; always_ff @(posedge clk) begin y <= pa::f(x) + 8'(M); case (q) pa::IDLE: q <= pa::RUN; pa::RUN: if (x[0]) q <= pa::END; default: q <= pa::IDLE; endcase end assign s = q; endmodule
//@ pk_var - clk=2
package pv; logic [3:0] cnt = 4'd3; endpackage
module pv1(input clk, input e); always_ff @(posedge clk) if (e) pv::cnt <= pv::cnt + 1; endmodule
module pk_var(input clk, input e, output [3:0] o); pv1 u(clk, e); assign o = pv::cnt; endmodule
//@ pk_unit_scope - clk=2
localparam [3:0] UK = 4'd11; function automatic [3:0] uf(input [3:0] a); return a ^ UK; endfunction
module pk_unit_scope(input clk, input [3:0] a, output logic [3:0] o); always_ff @(posedge clk) o <= uf(a) + $unit::UK; endmodule
//@ if_generic - clk=2
interface gif; logic [3:0] a, y; modport t(input a, output y); endinterface
module gen_u(interface p); assign p.y = p.a + 3; endmodule
module if_generic(input clk, input [3:0] a, output [3:0] y); gif g(); assign g.a = a; gen_u u(g.t); assign y = g.y; endmodule
//@ if_inout_port_expr - clk=2
interface dif; logic [7:0] bus; logic [1:0] sel; logic [3:0] l, h; assign bus = {h, l}; modport a(input sel, output .lo(l)); modport b(input sel, output .hi(h)); endinterface
module da(dif.a p); assign p.lo = {2{p.sel}}; endmodule module db(dif.b p); assign p.hi = ~{2{p.sel}}; endmodule
module if_inout_port_expr(input clk, input [1:0] s, output [7:0] o); dif d(); assign d.sel = s; da x(d); db y(d); assign o = d.bus; endmodule
//@ hier_up - clk=2
module hu(input clk, output logic [3:0] o); always_ff @(posedge clk) o <= hier_up.k + o; endmodule
module hier_up(input clk, input [3:0] a, output [3:0] o); wire [3:0] k = a ^ 4'd5; hu u(clk, o); endmodule
//@ lib_celldefine - clk=2
`celldefine
module dffx(q, d, ck, rn); output q; input d, ck, rn; reg q; always @(posedge ck or negedge rn) if (!rn) q <= 1'b0; else q <= d; endmodule
`endcelldefine
module lib_celldefine(input clk, input [3:0] d, input r, output [3:0] q); dffx f0(q[0], d[0], clk, r); dffx f1(.q(q[1]), .d(d[1]), .ck(clk), .rn(r)), f2(.q(q[2]), .d(q[1]), .ck(~clk), .rn(1'b1)); dffx f3(.q(q[3]), .d(d[3] ^ q[3]), .ck(clk), .rn()); endmodule
//@ gates_udp - clk=2
primitive mx(o, a, b, s); output o; input a, b, s; table 0 ? 1 : 0; 1 ? 1 : 1; ? 0 0 : 0; ? 1 0 : 1; 0 0 x : 0; 1 1 x : 1; endtable endprimitive
module gates_udp(input clk, input [3:0] a, output [6:0] o); mx m(o[0], a[0], a[1], a[2]); nand #1 (o[1], a[0], a[1], a[2]); xnor (o[2], a[0], a[3]); bufif1 (o[3], a[0], a[1]); not (o[4], o[5], a[2]); notif0 (o[6], a[3], a[2]); endmodule
