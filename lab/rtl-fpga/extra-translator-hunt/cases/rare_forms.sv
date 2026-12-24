//@ rf_enum_methods - clk=2
module rf_enum_methods(input clk, input r, output logic [2:0] q, n, p, output logic [31:0] k);
  typedef enum logic [2:0] {A = 1, B = 3, C = 4, D = 6} e_t; e_t s;
  always_ff @(posedge clk) if (r) s <= A; else s <= s.next(); assign q = s; assign n = s.next(2); assign p = s.prev(); assign k = s.num();
endmodule
//@ rf_enum_bad - clk=2
module rf_enum_bad(input clk, input [2:0] a, output logic [2:0] q, p);
  typedef enum logic [2:0] {A = 1, B = 3, C = 4} e_t; e_t s; assign s = e_t'(a); assign q = s.next(); assign p = s.prev();
endmodule
//@ rf_neg_range - clk=2
module rf_neg_range(input clk, input [7:0] a, input signed [2:0] i, output logic [4:-3] q, output logic [3:0] r, output logic z);
  logic [-1:-8] n; assign q = a; assign n = a; assign r = {q[4], q[-3], n[-1], n[-8]}; assign z = i >= -3 ? q[i] : 1'b0;
endmodule
//@ rf_neg_array - clk=2
module rf_neg_array(input clk, input [7:0] a, input signed [1:0] i, output logic [7:0] q, r);
  logic [7:0] m [-2:1]; always_ff @(posedge clk) begin m[i] <= a; q <= m[-2]; r <= m[i]; end
endmodule
//@ rf_up_range - clk=2
module rf_up_range(input clk, input [0:7] a, input [2:0] i, output logic [0:7] q, output logic [0:2] r, output logic [2:0] s);
  assign q = {a[i], a[1:7]}; assign r = a[i[1:0] +: 3]; assign s = a[7 - i[1:0] -: 3];
endmodule
//@ rf_offset_range - clk=2
module rf_offset_range(input clk, input [18:11] a, input [2:0] i, output logic [3:0] q, output logic [30:23] r);
  assign q = a[11 + i[1:0] +: 4]; always_ff @(posedge clk) begin r[23 + i[1:0] +: 4] <= a[14:11]; r[30 - i[0] -: 2] <= a[18:17]; end
endmodule
//@ rf_packed_dims - clk=2
module rf_packed_dims(input clk, input [23:0] a, input [1:0] i, input [2:0] j, output logic [1:0][0:2][3:0] q, output logic [3:0] r, output logic z);
  logic [1:0][0:2][3:0] p; assign p = a; always_ff @(posedge clk) begin q <= p; q[i[0]][1] <= p[1][i == 3 ? 2 : i]; q[0][2][j[1:0]] <= 1; end
  assign r = p[i[1]][j[0]]; assign z = p[1][2][j[1:0]];
endmodule
//@ rf_array_slice - clk=2
module rf_array_slice(input clk, input [7:0] a, output logic [7:0] q, r);
  logic [7:0] m [0:5], n [5:0];
  always_ff @(posedge clk) begin m[0] <= a; m[1:5] <= m[0:4]; n[5:3] <= n[3:1]; n[2:0] <= m[3:5]; q <= m[5]; r <= n[5] ^ n[0]; end
endmodule
//@ rf_array_whole - clk=2
module rf_array_whole(input clk, input [7:0] a, input c, output logic [7:0] q, output logic e);
  logic [7:0] m [0:2], n [0:2], z [2:0];
  always_ff @(posedge clk) begin m <= '{a, m[0], m[1]}; if (c) n <= m; else n <= '{default: 8'h11}; z = n; end
  assign q = z[0] ^ z[2]; assign e = m == n;
endmodule
//@ rf_array_pattern - clk=2
module rf_array_pattern(input clk, input [7:0] a, output logic [7:0] q, r);
  logic [7:0] m [0:4]; logic [3:0][7:0] p;
  always_comb begin m = '{0: a, 2: 8'h5, 4: a + 1, default: 8'h77}; p = '{3: a, default: 8'h3}; end
  assign q = m[1] ^ m[4]; assign r = p[3] ^ p[0] ^ m[2] ^ m[0];
endmodule
//@ rf_array_2d - clk=2
module rf_array_2d(input clk, input [7:0] a, input [1:0] i, input j, output logic [7:0] q, r);
  logic [7:0] m [0:3][0:1], n [0:1];
  always_ff @(posedge clk) begin m[i][j] <= a; n <= m[i]; m[~i] <= n; q <= n[j]; end assign r = m[i][~j];
endmodule
//@ rf_udp_comb - clk=2
primitive maj(o, a, b, c); output o; input a, b, c; table 0 0 ? : 0; 0 ? 0 : 0; ? 0 0 : 0; 1 1 ? : 1; 1 ? 1 : 1; ? 1 1 : 1; endtable endprimitive
module rf_udp_comb(input clk, input a, b, c, output q); maj u(q, a, b, c); endmodule
//@ rf_udp_seq - clk=2
primitive dff(q, c, d); output q; reg q; input c, d; table r 0 : ? : 0; r 1 : ? : 1; f ? : ? : -; ? * : ? : -; endtable endprimitive
module rf_udp_seq(input clk, input d, output q); dff u(q, clk, d); endmodule
//@ rf_gates - clk=2
module rf_gates(input clk, input [3:0] a, b, output [3:0] q, output r, s, t, u);
  and g0[3:0](q, a, b); nor g1(r, a[0], a[1], b[0]); xnor g2(s, a[2], b[2], b[3]); not g3(t, a[3]); buf g4(u, b[1]);
endmodule
//@ rf_tristate - clk=2
module rf_tristate(input clk, input a, b, e, output q, r);
  wire w; bufif1 g0(w, a, e); bufif0 g1(w, b, e); assign q = w; tri1 t; assign t = e ? a : 1'bz; assign r = t;
endmodule
//@ rf_tri0_bus - clk=2
module rf_tri0_bus(input clk, input [7:0] a, b, input [1:0] e, output [7:0] q);
  tri0 [7:0] t; assign t = e == 1 ? a : 8'hzz; assign t = e == 2 ? b : 8'hzz; assign q = t;
endmodule
//@ rf_wired - clk=2
module rf_wired(input clk, input [7:0] a, b, output [7:0] q, r);
  wand [7:0] w; wor [7:0] v; assign w = a; assign w = b; assign w[3:0] = 4'h9; assign v = a; assign v = b; assign v[1] = a[7]; assign q = w; assign r = v;
endmodule
//@ rf_supply - clk=2
module rf_supply(input clk, input a, output q, r); supply0 g; supply1 v; assign q = a ? g : v; assign r = v & a; endmodule
//@ rf_strength - clk=2
module rf_strength(input clk, input a, b, output q); wire w; assign (weak0, weak1) w = a; assign (strong0, strong1) w = b; assign q = w; endmodule
//@ rf_let - clk=2
module rf_let(input clk, input [3:0] a, b, output [4:0] q, output r); let s(x, y) = x + y; let gt(x) = x > 3; assign q = s(a, b); assign r = gt(a - b); endmodule
//@ rf_defparam - clk=2
module dp #(parameter W = 2, K = W * 2)(input [7:0] a, output [7:0] q); assign q = a[W-1:0] + K; endmodule
module rf_defparam(input clk, input [7:0] a, output [7:0] q, r); dp u(a, q); defparam u.W = 5; dp #(.K(9)) v(a, r); endmodule
//@ rf_type_param - clk=2
module tp #(parameter type T = logic [3:0])(input T a, output T q); assign q = a >>> 1; endmodule
module rf_type_param(input clk, input [7:0] a, output [7:0] q, r, output [3:0] s); tp #(logic signed [7:0]) u(a, q); tp #(logic [7:0]) v(a, r); tp w(a[3:0], s); endmodule
//@ rf_force - clk=2
module rf_force(input clk, input [7:0] a, input c, output logic [7:0] q);
  logic [7:0] r; always_ff @(posedge clk) r <= a; always_ff @(posedge clk) if (c) force r = 8'h55; else release r; assign q = r;
endmodule
//@ rf_proc_assign - clk=2
module rf_proc_assign(input clk, input [7:0] a, input c, output logic [7:0] q); always @(posedge clk) if (c) assign q = a; else deassign q; endmodule
//@ rf_power - clk=2
module rf_power(input clk, input [3:0] a, input signed [3:0] b, input [1:0] e, output [15:0] q, output signed [15:0] r, output [7:0] s);
  assign q = a ** e; assign r = b ** e; assign s = 8'(3 ** e);
endmodule
//@ rf_power_neg - clk=2
module rf_power_neg(input clk, input signed [3:0] b, input signed [2:0] e, output signed [15:0] r, t); assign r = 16'(b) ** e; assign t = -1 ** e; endmodule
//@ rf_case_eq - clk=2
module rf_case_eq(input clk, input [3:0] a, b, output q, r, s, t); assign q = a === b; assign r = a !== 4'b1x01; assign s = a ==? 4'b1?0?; assign t = a !=? 4'b0??1; endmodule
//@ rf_inside - clk=2
module rf_inside(input clk, input [7:0] a, b, output q, r, s); assign q = a inside {[8'd3:8'd9], 8'h4?, 8'd201}; assign r = !(a inside {[b:8'd200]}); assign s = $signed(a) inside {[-3:3]}; endmodule
//@ rf_real - clk=2
module rf_real(input clk, input [7:0] a, output [7:0] q); localparam real R = 2.5; localparam int K = R * 3; assign q = a + K; endmodule
//@ rf_string_param - clk=2
module rf_string_param(input clk, input a, output [15:0] q); parameter M = "ab"; assign q = a ? M : "c"; endmodule
//@ rf_union - clk=2
module rf_union(input clk, input [15:0] a, output [7:0] q, output [3:0] r, output logic [15:0] s);
  typedef struct packed {logic [3:0] x; logic signed [3:0] y; logic [7:0] z;} p_t; typedef union packed {p_t p; logic [15:0] w; logic [1:0][7:0] b;} u_t; u_t u, v;
  assign u.w = a; assign q = u.b[1] + u.p.y; assign r = u.p.y >>> 1; always_ff @(posedge clk) begin v.p.x <= u.p.x; v.b[0] <= u.b[1]; end assign s = v.w;
endmodule
//@ rf_struct_array - clk=2
module rf_struct_array(input clk, input [11:0] a, input [1:0] i, output logic [11:0] q, output logic [3:0] r);
  typedef struct packed {logic [3:0] x; logic [1:0][3:0] y;} p_t; p_t [3:0] v; p_t m [0:3];
  always_ff @(posedge clk) begin v[i] <= a; v[~i].y[0] <= a[3:0]; m[i].x <= a[7:4]; m[i].y[i[0]] <= a[11:8]; end assign q = v[0] ^ m[2]; assign r = v[i].y[i[1]] + m[i].x;
endmodule
//@ rf_signed_packed - clk=2
module rf_signed_packed(input clk, input [7:0] a, output logic signed [15:0] q, r, s);
  typedef struct packed signed {logic [3:0] x; logic signed [3:0] y;} p_t; p_t p; logic signed [1:0][3:0] v; assign p = a; assign v = a; assign q = p; assign r = v[1]; assign s = v;
endmodule
//@ rf_stream_unpack - clk=2
module rf_stream_unpack(input clk, input [31:0] a, output logic [31:0] q, r); logic [7:0] m [0:3]; always_comb begin {>>{m}} = a; q = {<<8{m}}; r = {m[0], m[3], m[1], m[2]}; end endmodule
//@ rf_concat_lhs - clk=2
module rf_concat_lhs(input clk, input [7:0] a, b, output logic [7:0] q, output logic [3:0] r, output logic c); always_ff @(posedge clk) begin {c, q[3:0], r[0], q[7:4]} <= a * b; {r[3:2], r[1]} <= a[2:0] + r[3:1]; end endmodule
//@ rf_concat_swap - clk=2
module rf_concat_swap(input clk, input [7:0] a, input c, output logic [7:0] q, r); always_ff @(posedge clk) begin if (c) {q, r} = {a, q}; else {q[3:0], r} = {r, q[7:4]}; end endmodule
//@ rf_nested_mux_lhs - clk=2
module rf_nested_mux_lhs(input clk, input [7:0] a, input [1:0] i, output logic [15:0] q); always_ff @(posedge clk) begin q[{i, 2'b0} +: 4] <= a[3:0]; q[{~i, 2'b0} +: 4] <= a[7:4]; q[i] <= 1'b1; end endmodule
//@ rf_generate_case - clk=2
module rf_generate_case(input clk, input [7:0] a, output [7:0] q);
  for (genvar i = 0; i < 8; i++) begin : g case (i % 3) 0: assign q[i] = a[7 - i]; 1: begin : h wire w = a[i] ^ a[0]; assign q[i] = w; end default: assign q[i] = g[i - 1].h.w; endcase end
endmodule
//@ rf_hier_ref - clk=2
module hr(input clk, input [7:0] a); logic [7:0] m; always_ff @(posedge clk) m <= a; endmodule
module rf_hier_ref(input clk, input [7:0] a, output logic [7:0] q); hr u(clk, a); always_ff @(posedge clk) begin q <= u.m; if (a == 3) u.m <= 8'h1; end endmodule
//@ rf_initial_loop - clk=2
module rf_initial_loop(input clk, input [3:0] a, output [7:0] q); logic [7:0] t [0:15]; initial for (int i = 0; i < 16; i++) t[i] = 8'(i * i) ^ (i > 0 ? t[i - 1] : 8'h5); assign q = t[a]; endmodule
//@ rf_always_star_gap - clk=2
module rf_always_star_gap(input clk, input [3:0] a, b, output logic [3:0] q); always @(a or b) q = a ^ b; endmodule
//@ rf_past - clk=2
module rf_past(input clk, input [3:0] a, output logic [3:0] q, output logic r, s, t); always_ff @(posedge clk) begin q <= $past(a); r <= $rose(a[0]); s <= $stable(a); t <= $changed(a[1]); end endmodule
//@ rf_past2 - clk=2
module rf_past2(input clk, input [3:0] a, input e, output logic [3:0] q, r); always_ff @(posedge clk) begin q <= $past(a, 3); r <= e ? $past(a, 2) : $past(q); end endmodule
//@ rf_bits_fn - clk=2
module rf_bits_fn(input clk, input [12:0] a, output [31:0] q, r); logic [3:0][2:0] m [0:4]; assign q = $bits(m) + $size(m, 2) + $high(a); assign r = $clog2(a) + $left(m) + $dimensions(m); endmodule
//@ rf_mintypmax - clk=2
module rf_mintypmax(input clk, input [3:0] a, output [3:0] q); parameter P = (1:2:3); assign q = a + P; endmodule
//@ rf_unsized - clk=2
module rf_unsized(input clk, input [39:0] a, output [39:0] q, r, s, output t); assign q = a + 'h1_0000_0000; assign r = '1; assign s = a & ~1; assign t = a == '1; endmodule
//@ rf_unsized_carry - clk=2
module rf_unsized_carry(input clk, input [15:0] a, b, output [15:0] q, r, s); assign q = (a + b) >> 1; assign r = (a + b + 0) >> 1; assign s = 16'(a + b) >> 1; endmodule
