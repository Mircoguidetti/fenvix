//@ nn_wor_bits - clk=2
module nn_wor_bits(input clk, input [3:0] a, b, c, output [3:0] q, r); wor [3:0] w; wand [3:0] v; assign w[1:0] = a[1:0]; assign w[2:1] = b[1:0]; assign w = c; assign v[3:2] = a[1:0]; assign v[2:0] = b[2:0]; assign v = {4{c[0]}} | 4'h6; assign q = w; assign r = v; endmodule
//@ nn_wor_same_bit - clk=2
module nn_wor_same_bit(input clk, input a, b, c, output [1:0] q); wor [1:0] w; assign w[0] = a; assign w[0] = b; assign w[1] = c; assign w[1] = a; assign q = w; endmodule
//@ nn_wand_whole - clk=2
module nn_wand_whole(input clk, input [79:0] a, b, c, output [79:0] q); wand [79:0] w; assign w = a; assign w = b | c; assign w = ~c; assign q = w; endmodule
//@ nn_wor_ports - clk=2
module wo(input [3:0] a, output [3:0] y); assign y = a ^ 4'h5; endmodule
module nn_wor_ports(input clk, input [3:0] a, b, output [3:0] q); wor [3:0] w; wo u(a, w); wo v(b, w); assign q = w; endmodule
//@ nn_triand - clk=2
module nn_triand(input clk, input [3:0] a, b, output [3:0] q, r); triand [3:0] w; trior [3:0] v; assign w = a, w = b; assign v = a, v = b; assign q = w; assign r = v; endmodule
//@ nn_strong_weak - clk=2
module nn_strong_weak(input clk, input a, b, output q, r); wire w, v; assign (strong0, strong1) w = a; assign (weak0, weak1) w = b; assign (weak0, strong1) v = a; assign (strong0, weak1) v = b; assign q = w; assign r = v; endmodule
//@ nn_strong_const - clk=2
module nn_strong_const(input clk, input a, output q, r, s); wire w, v, u; assign (strong0, strong1) w = 1'b1; assign (weak0, weak1) w = a; assign (weak0, weak1) v = 1'b0; assign (strong0, strong1) v = a; assign (supply0, supply1) u = 1'b0; assign (strong0, strong1) u = a; assign q = w; assign r = v; assign s = u; endmodule
//@ nn_pull - clk=2
module nn_pull(input clk, input a, e, output q, r); wire w, v; pullup (w); pulldown (v); assign w = e ? a : 1'bz; assign v = e ? a : 1'bz; assign q = w; assign r = v; endmodule
//@ nn_tri_bus - clk=2
module td(input e, input [7:0] d, output [7:0] y); assign y = e ? d : 8'hzz; endmodule
module nn_tri_bus(input clk, input [1:0] s, input [7:0] a, b, output [7:0] q); wire [7:0] w; td u0(s == 0, a, w), u1(s == 1, b, w), u2(s == 2, a ^ b, w), u3(s == 3, 8'h5a, w); assign q = w; endmodule
//@ nn_tri_inout - clk=2
module tp1(input e, d, inout p, output i); assign p = e ? d : 1'bz; assign i = p; endmodule
module nn_tri_inout(input clk, input e, a, b, output q, r); wire w; tp1 u(e, a, w, q), v(~e, b, w, r); endmodule
//@ nn_tri_part - clk=2
module nn_tri_part(input clk, input e, input [7:0] a, output [7:0] q); wire [7:0] w; assign w[3:0] = e ? a[3:0] : 4'hz; assign w[3:0] = e ? 4'hz : a[7:4]; assign w[7:4] = a[3:0] + 1; assign q = w; endmodule
//@ nn_bufif - clk=2
module nn_bufif(input clk, input e, a, b, output q, r); wire w, v; bufif1 (w, a, e); bufif0 (w, b, e); notif1 (v, a, e); notif0 (v, b, e); assign q = w; assign r = v; endmodule
//@ nn_inst_array - clk=2
module ia(input [3:0] a, input c, output [3:0] y); assign y = c ? a + 4'd1 : ~a; endmodule
module nn_inst_array(input clk, input [15:0] a, input [3:0] c, output [15:0] q); ia u[3:0](a, c, q); endmodule
//@ nn_inst_array_down - clk=2
module ib(input [3:0] a, input c, output [3:0] y); assign y = c ? a + 4'd1 : ~a; endmodule
module nn_inst_array_down(input clk, input [15:0] a, input [0:3] c, output [15:0] q); ib u[0:3](.a(a), .c(c), .y(q)); endmodule
//@ nn_inst_array_unpacked - clk=2
module ic(input [7:0] a, input c, output [7:0] y); assign y = c ? a + 8'd1 : ~a; endmodule
module nn_inst_array_unpacked(input clk, input [7:0] a, input c, output [7:0] q, r); wire [7:0] i[3:0], o[3:0]; for (genvar k = 0; k < 4; k++) assign i[k] = a + k * 3; ic u[3:0](i, c, o); assign q = o[0] ^ o[1]; assign r = o[2] - o[3]; endmodule
//@ nn_inst_array_slice - clk=2
module id(input [7:0] a, output [7:0] y); assign y = a ^ 8'h3c; endmodule
module nn_inst_array_slice(input clk, input [7:0] a, output [7:0] q, r); wire [7:0] i[0:3], o[0:3]; for (genvar k = 0; k < 4; k++) assign i[k] = a + k * 3; id u[0:1](i[2:3], o[0:1]); id v[0:1](i[0:1], o[2:3]); assign q = o[0] - o[1]; assign r = o[2] - o[3]; endmodule
//@ nn_gen_alternatives - clk=2
module ga #(parameter K = 0)(input [7:0] a, output [7:0] y); if (K == 0) begin : g wire [7:0] t = a + 1; end else if (K == 1) begin : g wire [7:0] t = a - 1; end else begin : g wire [3:0] t = a[7:4]; end assign y = g.t; endmodule
module nn_gen_alternatives(input clk, input [7:0] a, output [7:0] q, r, s); ga #(0) u(a, q); ga #(1) v(a, r); ga #(2) w(a, s); endmodule
//@ nn_gen_names - clk=2
module nn_gen_names(input clk, input [7:0] a, output logic [7:0] q, r); for (genvar i = 0; i < 3; i++) begin : g logic [7:0] x; always_ff @(posedge clk) x <= a + i; if (i == 1) begin : h assign q = g[0].x ^ g[2].x; end end logic [7:0] g_x; assign g_x = a; assign r = g[1].x + g_x; endmodule
//@ nn_shadow - clk=2
module nn_shadow(input clk, input [3:0] a, output logic [3:0] q, r); logic [3:0] t; always_comb t = ~a; always_comb begin : b logic [3:0] t; t = a + 1; begin : c logic [3:0] t; t = a - 1; q = t; end r = t ^ q; end endmodule
//@ nn_param_shadow - clk=2
package pk; parameter W = 5; function automatic logic [W-1:0] f(input logic [W-1:0] x); return x + W; endfunction endpackage
module nn_param_shadow import pk::*; #(parameter W = 3)(input clk, input [7:0] a, output [7:0] q, r); assign q = f(a[W-1:0]); assign r = pk::f(a[pk::W-1:0]) + W; endmodule
//@ nn_param_sign - clk=2
module ps #(parameter P = 0, parameter signed [7:0] S = 0, parameter [7:0] U = 0)(input signed [7:0] a, output [15:0] y, output l, m, n); assign y = a + P; assign l = a < P; assign m = a < S; assign n = a < U; endmodule
module nn_param_sign(input clk, input signed [7:0] a, output [15:0] q, r, output [5:0] c); ps #(.P(4'd9), .S(8'hf0), .U(-3)) u(a, q, c[0], c[1], c[2]); ps #(.P(-4'sd3), .S(-1), .U(8'sd100)) v(a, r, c[3], c[4], c[5]); endmodule
//@ nn_param_untyped - clk=2
module pu #(parameter P = 1)(input [7:0] a, output [31:0] y, output [7:0] b); assign y = $bits(P); assign b = {a[3:0], a[7:4]} ^ P; endmodule
module nn_param_untyped(input clk, input [7:0] a, output [31:0] q, r, s, output [23:0] b); pu u(a, q, b[7:0]); pu #(1'b1) v(a, r, b[15:8]); pu #(12'sd1) w(a, s, b[23:16]); endmodule
//@ nn_out_expr - clk=2
module oe(input [7:0] a, output [7:0] y, output [3:0] z); assign y = a + 1; assign z = a[5:2]; endmodule
module nn_out_expr(input clk, input [7:0] a, output [11:0] q, output [5:0] r); wire [2:0] h; oe u(.a(a), .y({q[3:0], h, r[5]}), .z(r[3:0])); assign q[11:4] = {5'd0, h}; assign r[4] = 0; endmodule
//@ nn_port_widths - clk=2
module pw(input signed [3:0] a, input [3:0] b, output signed [3:0] y, output [3:0] z); assign y = a; assign z = b; endmodule
module nn_port_widths(input clk, input signed [2:0] a, input [6:0] b, output signed [7:0] q, output [7:0] r, output [2:0] s); pw u(a, b, q, r); wire [3:0] n; pw v(.a(b[6:3]), .b(a), .y(s), .z(n)); endmodule
//@ nn_unconnected - clk=2
module uc(input a = 1'b1, input [3:0] b = 4'h9, output [3:0] y, z); assign y = {4{a}} ^ b; assign z = b + 1; endmodule
module nn_unconnected(input clk, input [3:0] c, output [3:0] q, r); uc u(.b(c), .y(q), .z()); uc v(.y(r)); endmodule
//@ nn_event_t0 - clk=2
module nn_event_t0(input clk, input [3:0] a, output logic [3:0] q, r); logic s = 1; logic [3:0] t = 4'd3; always @(s) q = q + 1; always @(t) r = r + 1; initial begin q = 0; r = 0; end always_ff @(posedge clk) begin s <= a[0]; t <= a; end endmodule
//@ nn_edge_t0 - clk=2
module nn_edge_t0(input clk, input a, output logic [3:0] q, r); logic s = 1, n = 0; initial begin q = 0; r = 0; end always @(posedge s) q <= q + 1; always @(negedge n) r <= r + 1; always_ff @(posedge clk) begin s <= a; n <= ~a; end endmodule
//@ nn_alias_port - clk=2
module ap(.x(p), .y({hi, lo})); input p; output hi, lo; assign hi = p; assign lo = ~p; endmodule
module nn_alias_port(input clk, input a, output [1:0] q); ap u(.x(a), .y(q)); endmodule
