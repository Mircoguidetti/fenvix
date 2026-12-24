//@ cat_shift_low - clk=2
module cat_shift_low(input clk, input signed [7:0] a, input [2:0] s, input [63:0] b, output [71:0] q);
  assign q = {b, a >>> s};
endmodule
//@ cat_shift_high - clk=2
module cat_shift_high(input clk, input signed [7:0] a, input [2:0] s, input [63:0] b, output [71:0] q);
  assign q = {a >>> s, b};
endmodule
//@ cat_shift_mid - clk=2
module cat_shift_mid(input clk, input signed [6:0] a, input signed [4:0] c, input [2:0] s, input [63:0] b, output logic [80:0] q);
  always_ff @(posedge clk) q <= {b[31:0], c >>> s, a >>> s, c >>> 1, b[63:32]};
endmodule
//@ cat_sub_low - clk=2
module cat_sub_low(input clk, input [4:0] a, c, input [90:0] b, output [97:0] q);
  assign q = {b, 1'b0, 5'(a - c), 1'b1};
endmodule
//@ cat_neg_reduced - clk=2
module cat_neg_reduced(input clk, input [4:0] a, c, input [63:0] b, output q);
  assign q = ^{b, -a, ~c};
endmodule
//@ pow2_wide_wire - clk=2
module pow2_wide_wire(input clk, input [6:0] s, output [99:0] q);
  wire [99:0] two = 100'd2;
  assign q = two ** s;
endmodule
//@ pow2_quad_wire - clk=2
module pow2_quad_wire(input clk, input [5:0] s, output [49:0] q);
  wire [49:0] two = 50'd2;
  assign q = two ** s;
endmodule
//@ pow2_wide_direct - clk=2
module pow2_wide_direct(input clk, input [6:0] s, output [99:0] q);
  assign q = 100'd2 ** s;
endmodule
//@ pow2_signed - clk=2
module pow2_signed(input clk, input signed [6:0] s, output signed [69:0] q);
  wire signed [69:0] two = 70'sd2;
  assign q = two ** s;
endmodule
//@ pow2_port - clk=2
module pw(input [79:0] base, input [6:0] e, output [79:0] y); assign y = base ** e; endmodule
module pow2_port(input clk, input [6:0] s, output [79:0] q); pw u(80'd2, s, q); endmodule
//@ huge_shift_right - clk=2
module huge_shift_right(input clk, input [31:0] a, output [31:0] q);
  wire [63:0] n = 64'h1_0000_0004;
  assign q = a >> n;
endmodule
//@ huge_shift_left - clk=2
module huge_shift_left(input clk, input [31:0] a, output [31:0] q);
  wire [63:0] n = 64'h1_0000_0004;
  assign q = a << n;
endmodule
//@ huge_shift_signed - clk=2
module huge_shift_signed(input clk, input signed [31:0] a, output signed [31:0] q);
  wire [63:0] n = 64'h1_0000_0004;
  assign q = a >>> n;
endmodule
//@ huge_shift_cat - clk=2
module huge_shift_cat(input clk, input [15:0] a, b, output [31:0] q, r);
  wire [39:0] n = 40'h1_0000_0003;
  assign q = {a, b} >> n;
  assign r = {b, a} << n;
endmodule
//@ huge_shift_sel - clk=2
module huge_shift_sel(input clk, input [63:0] a, output [31:0] q, r);
  wire [39:0] n = 40'h2_0000_0003;
  assign q = a[40:9] >> n;
  assign r = a[50:19] << n;
endmodule
//@ huge_shift_direct - clk=2
module huge_shift_direct(input clk, input [31:0] a, output [31:0] q, r, output signed [31:0] t);
  assign q = a >> 64'h1_0000_0004;
  assign r = a << 64'h1_0000_0004;
  assign t = $signed(a) >>> 64'h1_0000_0004;
endmodule
//@ huge_shift_wide - clk=2
module huge_shift_wide(input clk, input [99:0] a, output [99:0] q, r, output signed [99:0] t);
  wire [79:0] n = 80'h1_0000_0000_0000_0005;
  assign q = a >> n;
  assign r = a << n;
  assign t = $signed(a) >>> n;
endmodule
//@ huge_shift_msb - clk=2
module huge_shift_msb(input clk, input [31:0] a, output [31:0] q);
  wire [39:0] n = 40'h1_0000_001f;
  assign q = {32{1'(a >> n)}};
endmodule
//@ top_word_ones - clk=2
module top_word_ones(input clk, input [6:0] s, input c, output logic [69:0] q, output z);
  logic [69:0] r;
  always_ff @(posedge clk) if (c) r <= 0; else r[s +: 5] <= '1;
  assign q = r; assign z = r == 70'h3f_ffff_ffff_ffff_ffff;
endmodule
//@ top_word_ones_blocking - clk=2
module top_word_ones_blocking(input clk, input [6:0] s, output logic [69:0] q, output logic z, output logic [31:0] t);
  logic [69:0] r;
  always_comb begin r = 0; r[s +: 9] = 9'h1ff; q = r; z = ^r; t = 32'(r >> 60); end
endmodule
//@ top_word_ones_big - clk=2
module top_word_ones_big(input clk, input [6:0] s, input [69:0] d, output logic [6:0] n, output logic [69:0] sh);
  logic [69:0] r;
  always_comb begin r = d; r[s +: 40] = '1; end
  assign n = 7'($countones(r)); assign sh = r >> 3;
endmodule
//@ top_word_data - clk=2
module top_word_data(input clk, input [6:0] s, input [39:0] d, output logic [6:0] n, output logic lt);
  logic [69:0] r, p;
  always_ff @(posedge clk) begin r[s +: 40] <= d; p <= r; end
  assign n = 7'($countones(r)); assign lt = r < p;
endmodule
//@ top_word_down - clk=2
module top_word_down(input clk, input [6:0] s, input [39:0] d, output logic [6:0] n, output logic lt);
  logic [0:69] r, p;
  always_ff @(posedge clk) begin r[s -: 40] <= d; p <= r; end
  assign n = 7'($countones(r)); assign lt = r < p;
endmodule
//@ red_xor_one - clk=2
module red_xor_one(input clk, input a, b, output q, r);
  wire [31:0] w = {31'b0, a ^ b};
  wire [63:0] v = {63'b0, a & b};
  assign q = ^w; assign r = ^v;
endmodule
//@ red_xor_one_local - clk=2
module red_xor_one_local(input clk, input [7:0] a, b, output logic [3:0] q);
  function automatic logic par(input [31:0] x); return ^x; endfunction
  always_comb begin automatic logic t = a < b; q[0] = par({31'b0, t}); q[1] = ~^{7'b0, t}; q[2] = par(32'(t)); q[3] = &{t}; end
endmodule
//@ red_xor_signed - clk=2
module red_xor_signed(input clk, input signed a, output logic q, r, t);
  wire signed [31:0] w = a;
  wire signed [4:0] v = a;
  assign q = ^w; assign r = ^v; assign t = &w;
endmodule
//@ wide_shift_amount - clk=2
module wide_shift_amount(input clk, input signed [4:0] a, input [69:0] s, input k, output logic signed [4:0] q, output logic signed [15:0] r, output logic signed [40:0] t);
  wire [69:0] n = k ? s : 70'(s[5:0]);
  assign q = a >>> n; assign r = a >>> n; assign t = a >>> n;
endmodule
//@ wide_shift_amount_cut - clk=2
module wide_shift_amount_cut(input clk, input signed [39:0] a, input [5:0] s, output logic [7:0] q, output logic [31:0] r);
  wire [69:0] n = 70'(s);
  assign q = 8'(a >>> n); assign r = 32'(a >>> n);
endmodule
//@ wide_shift_amount_sel - clk=2
module wide_shift_amount_sel(input clk, input signed [31:0] a, input [6:0] s, output logic [7:0] q, r);
  wire [69:0] n = 70'(s);
  wire signed [31:0] x = a >>> n;
  assign q = x[7:0]; assign r = x[31:24];
endmodule
//@ dirty_temp_and - clk=2
module dirty_temp_and(input clk, input [4:0] a, b, output logic [3:0] q);
  always_comb begin automatic logic [4:0] t = a + b;
    q[0] = t[0] & t[1] & t[2] & t[3] & t[4]; q[1] = t[0] | t[1] | t[2] | t[3] | t[4];
    q[2] = t[4] ^ t[3] ^ t[2] ^ t[1] ^ t[0]; q[3] = ~t[4] & ~t[3] & ~t[2]; end
endmodule
//@ dirty_temp_func - clk=2
module dirty_temp_func(input clk, input [4:0] a, b, c, output logic [5:0] q);
  function automatic logic [2:0] f(input [4:0] x, y); logic [4:0] t; t = x - y; return {&t, |t, ^t}; endfunction
  always_ff @(posedge clk) q <= {f(a, b), f(b, c)};
endmodule
//@ dirty_temp_shift - clk=2
module dirty_temp_shift(input clk, input [4:0] a, b, input [2:0] s, output logic [4:0] q, output logic z);
  always_comb begin automatic logic [4:0] t = a << s; automatic logic [4:0] u = ~b; q = t >> 1; z = (t[4] & u[4]) | (t[3] & u[3]) | (t[2] & u[2]); end
endmodule
//@ dirty_temp_mux - clk=2
module dirty_temp_mux(input clk, input [6:0] a, b, input c, output logic [3:0] q);
  always_ff @(posedge clk) begin automatic logic [6:0] t; if (c) t = a - b; else t = -b;
    q[0] <= t[6] & t[5]; q[1] <= t == 7'h7f; q[2] <= &t[6:3]; q[3] <= |(t & 7'h70); end
endmodule
//@ sext_bit - clk=2
module sext_bit(input clk, input signed a, output logic signed [31:0] q, output logic signed [7:0] r, output logic signed [63:0] t);
  assign q = a >>> 3; assign r = a >>> 1; assign t = a >>> 5;
endmodule
//@ sext_bit_local - clk=2
module sext_bit_local(input clk, input [7:0] a, b, output logic signed [31:0] q, output logic signed [7:0] r, output logic [63:0] t);
  always_comb begin automatic logic signed s = a < b; q = s; r = s >>> 1; t = 64'(s); end
endmodule
//@ sext_bit_func - clk=2
module sext_bit_func(input clk, input [7:0] a, b, output logic signed [31:0] q, output logic [31:0] r, output logic [99:0] t);
  function automatic signed [31:0] ex(input signed s); return s >>> 2; endfunction
  function automatic [99:0] ew(input signed s); return 100'(s); endfunction
  assign q = ex(a == b); assign r = ex(a[0]) + 1; assign t = ew(a > b);
endmodule
//@ sext_two - clk=2
module sext_two(input clk, input [3:0] a, output logic signed [31:0] q, output logic signed [63:0] r);
  wire signed [1:0] s = a[2:1];
  assign q = s >>> 1; assign r = s * 3;
endmodule
//@ not_compare_ext - clk=2
module not_compare_ext(input clk, input [7:0] a, b, output [31:0] q, output [63:0] r, output [40:0] t, output [95:0] w);
  assign q = ~32'(a == b); assign r = 64'(~32'(a < b)); assign t = {~32'(a > b), 9'h0}; assign w = {~32'(a != b), ~32'(a >= b), 32'd5};
endmodule
//@ not_compare_uses - clk=2
module not_compare_uses(input clk, input [7:0] a, b, input [31:0] c, output [5:0] q);
  wire [31:0] n = ~32'(a == b);
  wire [31:0] m = -32'(a < b);
  assign q = {n < c, m > c, n >= 32'h8000_0000, m == 32'hffff_ffff, n[31], ^m[31:5]};
endmodule
//@ merge_and_cond - clk=2
module merge_and_cond(input clk, input c, input [7:0] a, b, output logic [7:0] q, r, output logic s, t, u);
  always_ff @(posedge clk) begin q <= c ? a : b; s <= a[0] & c; r <= c ? b : 8'd3; t <= c & (a[7:0] == b); u <= c; end
endmodule
//@ merge_and_mask - clk=2
module merge_and_mask(input clk, input [2:0] k, input [7:0] a, b, output logic [7:0] q, r, x, output logic s, t, u);
  wire c = k == 3'd2;
  always_ff @(posedge clk) begin q <= c ? a + 1 : b; s <= (a > b) & c; r <= {7'b0, c} & a; t <= c & ~a[3]; u <= ~c; x <= c ? 8'h1 : x; if (c) x[3] <= b[0]; end
endmodule
//@ merge_struct_write - clk=2
module merge_struct_write(input clk, input c, input [7:0] a, b, output logic [7:0] q, r);
  typedef struct {logic [7:0] x; logic [7:0] y;} p_t;
  p_t p, p2;
  always_ff @(posedge clk) begin
    if (c) p.x <= a; if (!c) p.y <= b; p2.x <= c ? p.y : p2.x; p2.y <= c ? p.x : p.y; end
  assign q = p2.x ^ p.x; assign r = p2.y + p.y;
endmodule
//@ merge_struct_block - clk=2
module merge_struct_block(input clk, input c, input [7:0] a, b, output logic [7:0] q, r);
  typedef struct {logic [7:0] x; logic [7:0] y;} p_t;
  p_t p;
  always_ff @(posedge clk) begin
    p.x = c ? a : b; p.y = c ? p.x + 1 : p.x; p.x = c ? p.y : 8'd9; q <= c ? p.x : p.y; r <= c ? p.y : p.x; end
endmodule
//@ merge_array_block - clk=2
module merge_array_block(input clk, input c, input [1:0] i, input [7:0] a, b, output logic [7:0] q, r);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) begin
    m[0] = c ? a : m[1]; m[i] = c ? b : m[0]; q <= c ? m[0] : m[i]; m[1] = c ? m[i] : a; r <= c ? m[1] : m[0]; end
endmodule
//@ merge_changed_cond - clk=2
module merge_changed_cond(input clk, input d, input [7:0] a, b, output logic [7:0] q, r, t);
  logic c;
  always_ff @(posedge clk) begin
    q = c ? a : b; r = c ? q : a; c = c ? d : ~d; t = c ? q : r; q = c ? t : 8'd1; end
endmodule
//@ countbits_wide - clk=2
module countbits_wide(input clk, input [69:0] a, input [63:0] b, output [31:0] q, r, s, t);
  assign q = $countbits(a, '1); assign r = $countbits(a, '0); assign s = $countbits({b, b}, '1, '0); assign t = $countbits(b, '0);
endmodule
//@ countbits_exact - clk=2
module countbits_exact(input clk, input [95:0] a, output [31:0] q, r); assign q = $countbits(a, '1); assign r = $countbits(a, '0); endmodule
//@ onehot_wide - clk=2
module onehot_wide(input clk, input [6:0] s, t, input e, output q, r, u);
  wire [99:0] a = (100'd1 << s) | (e ? 100'd1 << t : 100'd0);
  assign q = $onehot(a); assign r = $onehot0(a); assign u = $countones(a) == 2;
endmodule
//@ stream_left - clk=2
module stream_left(input clk, input [22:0] a, input [69:0] b, output [22:0] q, r, output [69:0] s, t);
  assign q = {<<{a}}; assign r = {<<5{a}}; assign s = {<<8{b}}; assign t = {<<16{b}};
endmodule
//@ stream_wire - clk=2
module stream_wire(input clk, input [12:0] a, input [18:0] b, output [31:0] q, output [12:0] c, output [18:0] d);
  assign q = {<<4{a, b}}; assign {c, d} = {<<3{a, b}};
endmodule
//@ div_signed_edges - clk=2
module div_signed_edges(input clk, input signed [7:0] a, b, input signed [39:0] c, d, output signed [7:0] q, r, output signed [39:0] s, t);
  assign q = b == 0 ? 0 : a / b; assign r = b == 0 ? 0 : a % b; assign s = d == 0 ? 0 : c / d; assign t = d == 0 ? 0 : c % d;
endmodule
//@ div_signed_wide - clk=2
module div_signed_wide(input clk, input signed [69:0] a, input signed [9:0] b, input k, output signed [69:0] q, r);
  wire signed [69:0] m = k ? {1'b1, 69'b0} : a; wire signed [69:0] n = b == 0 ? 70'sd1 : (k ? -70'sd1 : 70'(b));
  assign q = m / n; assign r = m % n;
endmodule
//@ div_pow2_signed - clk=2
module div_pow2_signed(input clk, input signed [15:0] a, output signed [15:0] q, r, output [15:0] s, t);
  wire signed [15:0] eight = 16'sd8; wire [15:0] u = a; wire [15:0] v = 16'd16;
  assign q = a / eight; assign r = a % eight; assign s = u / v; assign t = u % v;
endmodule
//@ mul_pow2 - clk=2
module mul_pow2(input clk, input signed [15:0] a, input [69:0] w, output signed [31:0] q, output [69:0] r, s, t);
  wire signed [31:0] eight = 32'sd8; wire [69:0] big = 70'h10_0000_0000_0000_0000;
  assign q = a * eight; assign r = w * big; assign s = w / big; assign t = w % big;
endmodule
