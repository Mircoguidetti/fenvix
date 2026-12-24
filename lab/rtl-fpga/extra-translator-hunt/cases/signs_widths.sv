//@ int_div - clk=2
// 16-bit elements of an array: the C++ of Verilator gives them the type int
module int_div(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] q, output [31:0] r, output lt);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ({16'b0, m[0]} - {16'b0, m[1]}) / {16'b0, m[2]};
  assign r = ({16'b0, m[0]} - {16'b0, m[1]}) % {16'b0, m[2]};
  assign lt = ({16'b0, m[0]} - {16'b0, m[1]}) < {16'b0, m[2]};
endmodule
//@ int_shl_shr - clk=2
module int_shl_shr(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] q);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (({16'b0, m[0]} - {16'b0, m[1]}) << 1) >> 4;
endmodule
//@ int_wire_shr - clk=2
module int_wire_shr(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] q);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] diff = {16'b0, m[0]} - {16'b0, m[1]};
  assign q = diff >> 4;
endmodule
//@ int_wire_div8 - clk=2
module int_wire_div8(input clk, input we, input [1:0] a, input [7:0] d, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] diff = 32'(m[0]) - 32'(m[1]);
  wire [31:0] eight = 32'd8;
  assign q = diff / eight;
endmodule
//@ int_wire_lt - clk=2
module int_wire_lt(input clk, input we, input [1:0] a, input [7:0] d, output q, output g);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] x = 32'(m[0]) - 32'(m[1]);
  wire [31:0] y = 32'(m[2]) - 32'(m[3]);
  assign q = x < y;
  assign g = x >= y;
endmodule
//@ int_auto_shr - clk=2
module int_auto_shr(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin automatic logic [31:0] t = 32'(m[0]) - 32'(m[1]); q = t >> 3; end
endmodule
//@ int_func_shr - clk=2
module int_func_shr(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:3];
  function automatic [31:0] half(input [31:0] x); return x >> 1; endfunction
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = half(32'(m[0]) - 32'(m[1]));
endmodule
//@ int_reg_shr - clk=2
module int_reg_shr(input clk, input we, input [1:0] a, input [7:0] d, output logic [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) begin if (we) m[a] <= d; q <= (32'(m[0]) - 32'(m[1])) >> 2; end
endmodule
//@ int_not_wire - clk=2
module int_not_wire(input clk, input [3:0] a, b, output [31:0] q, output [31:0] p, output lt);
  wire [31:0] n = ~{31'b0, a == b};
  assign q = n >> 5;
  wire [31:0] k = {31'b0, a < b} - 32'd1;
  assign p = k >> 7;
  assign lt = n < {31'b0, a > b};
endmodule
//@ int_sum - clk=2
module int_sum(input clk, input [3:0] a, b, output [31:0] q, r, s);
  assign q = (32'(a == b) - 32'(a > b)) >> 3;
  assign r = (32'(a == b) - 32'(a > b)) / 32'(a[0] ^ b[0]);
  assign s = 32'(a == b) * (32'd0 - 32'(a[0] == b[1])) >> 3;
endmodule
//@ int_to_64 - clk=2
module int_to_64(input clk, input we, input [1:0] a, input [15:0] d, output [63:0] q, output [63:0] c, output [32:0] e, output [99:0] w);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 64'({16'b0, m[0]} - {16'b0, m[1]});
  assign c = {32'(m[0]) - 32'(m[1]), 32'(m[2]) - 32'(m[3])};
  assign e = {1'b0, 32'(m[0]) - 32'(m[1])} + 33'd1;
  assign w = 100'(32'(m[0]) - 32'(m[1]));
endmodule
//@ int_mul - clk=2
module int_mul(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] q, output [31:0] h);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 32'(m[0]) * 32'(m[1]);
  assign h = (32'(m[0]) * 32'(m[1])) >> 16;
endmodule
//@ int_mul_wire - clk=2
module int_mul_wire(input clk, input we, input [1:0] a, input [15:0] d, output [15:0] h, output big);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] p = m[0] * m[1];
  assign h = p[31:16];
  assign big = p > 32'(m[2]);
endmodule
//@ int_cond - clk=2
module int_cond(input clk, input we, s, input [1:0] a, input [15:0] d, output [31:0] h, output [31:0] g);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign h = (s ? 32'(m[0]) - 32'(m[1]) : ~32'(m[2])) >> 9;
  wire [31:0] x = s ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign g = x >> 1;
endmodule
//@ int_port_shr - clk=2
module sh1(input [31:0] x, output [31:0] y); assign y = x >> 1; endmodule
module int_port_shr(input clk, input we, input [1:0] a, input [15:0] d, output [31:0] h);
  logic [15:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  sh1 u(.x({16'b0, m[0]} - {16'b0, m[1]}), .y(h));
endmodule
//@ mixed_sign_cmp - clk=2
module mixed_sign_cmp(input clk, input signed [7:0] a, input signed [3:0] b, input [3:0] u, output [7:0] o);
  assign o[0] = a < b;
  assign o[1] = a < u;
  assign o[2] = a < $signed(u);
  assign o[3] = a < -4'sd8;
  assign o[4] = (a >>> 1) > b;
  assign o[5] = (a + b) > 8'sd100;
  assign o[6] = $signed({a}) < $signed({b, 1'b0});
  assign o[7] = a[7:0] < b;
endmodule
//@ sshift_ctx - clk=2
module sshift_ctx(input clk, input signed [7:0] a, input [4:0] n, input u, output [15:0] p, q, r, output signed [15:0] s, output [15:0] t);
  assign p = a >>> n;
  assign q = u ? a >>> n : 16'h0;
  assign r = {a >>> n};
  assign s = (a <<< 3) >>> n;
  assign t = $signed(a >>> n) + 16'sd1;
endmodule
//@ sshift_wide - clk=2
module sshift_wide(input clk, input signed [39:0] a, input signed [69:0] c, input [7:0] n, output signed [39:0] p, output signed [69:0] q, output signed [79:0] r, output [31:0] s);
  assign p = a >>> n;
  assign q = c >>> n[5:0];
  assign r = a >>> n[5:0];
  assign s = $signed(a[31:0]) >>> n;
endmodule
//@ shift_by_wide - clk=2
module shift_by_wide(input clk, input [31:0] a, input [63:0] q, input [39:0] n, input [69:0] w, output [31:0] o1, o2, o3, output [63:0] o4, o5, output [31:0] o6, o7);
  assign o1 = a << n; assign o2 = a >> n; assign o3 = $signed(a) >>> n;
  assign o4 = q << w; assign o5 = $signed(q) >>> w; assign o6 = a >> w; assign o7 = $signed(a) >>> w;
endmodule
//@ pow_all - clk=2
module pow_all(input clk, input signed [7:0] a, input signed [3:0] b, input [7:0] c, input [3:0] e, output [15:0] o1, o2, o3, o4, output [31:0] o5, output [39:0] o6, output [79:0] o7);
  assign o1 = a ** b; assign o2 = c ** e; assign o3 = a ** e; assign o4 = c ** b;
  assign o5 = 2 ** e; assign o6 = (-3) ** e; assign o7 = 80'(c) ** e;
endmodule
//@ div_signs - clk=2
module div_signs(input clk, input signed [7:0] a, b, input [7:0] c, input signed [39:0] d, e, input signed [79:0] f, g, output signed [7:0] q1, r1, output [7:0] q2, output signed [15:0] q3, r3, output signed [39:0] q4, r4, output signed [79:0] q5, r5);
  assign q1 = b == 0 ? 0 : a / b; assign r1 = b == 0 ? 0 : a % b;
  assign q2 = c == 0 ? 0 : a / c;
  assign q3 = b == 0 ? 0 : a / b; assign r3 = b == 0 ? 0 : a % b;
  assign q4 = e == 0 ? 0 : d / e; assign r4 = e == 0 ? 0 : d % e;
  assign q5 = g == 0 ? 0 : f / g; assign r5 = g == 0 ? 0 : f % g;
endmodule
//@ neg_literals - clk=2
module neg_literals(input clk, input [7:0] a, output [15:0] o1, o2, o3, o4, output o5, o6);
  assign o1 = a + -8'd1; assign o2 = a * -1; assign o3 = -a; assign o4 = ~a;
  assign o5 = (a - 8'd1) > 8'd250; assign o6 = (a - 1) > 250;
endmodule
//@ carry_context - clk=2
module carry_context(input clk, input [7:0] a, b, output [7:0] avg, avg2, output c, output [8:0] s, output [7:0] cat);
  assign avg = (a + b) >> 1; assign avg2 = (a + b + 0) >> 1;
  assign {c, cat} = a + b; assign s = {a + b};
endmodule
//@ bitop_tree - clk=2
module bitop_tree(input clk, input [31:0] a, input [31:0] b, input [63:0] c, output [11:0] o);
  assign o[0] = a[0] & a[1] & ~a[2] & a[31];
  assign o[1] = a[0] ^ a[5] ^ ~a[7] ^ b[3] ^ 1'b1;
  assign o[2] = a[0] | ~a[1] | b[0] | ~b[31];
  assign o[3] = (a[3] & a[3]) ^ (a[4] ^ a[4]) ^ a[5];
  assign o[4] = (a & 32'h80000001) == 32'h80000001 && !a[4];
  assign o[5] = ^(a & 32'h0ff0) ^ ^b[15:4];
  assign o[6] = ~(&a[3:0]) | (|a[7:4] & ~a[0]);
  assign o[7] = c[0] & c[33] & ~c[63] & a[0];
  assign o[8] = ^{c[63], c[31], c[32], c[0]};
  assign o[9] = a[4] & ~a[4] | b[9];
  assign o[10] = (a[7:0] == 8'h5a) & a[8] & ~a[9];
  assign o[11] = !(a[1] == 1'b0) ^ (a[2] != 1'b1) ^ c[40];
endmodule
//@ const_folds - clk=2
module const_folds(input clk, input [7:0] a, input [3:0] n, output [7:0] o1, o2, o3, o4, o5, o6, output [2:0] f);
  assign o1 = (a >> 3) >> 6; assign o2 = (a << 3) >> 3; assign o3 = (a >> n) >> n; assign o4 = ((a & 8'hf0) >> 4) | ((a & 8'h0f) << 4);
  assign o5 = {a[3:0], a[7:4]} & 8'h3c; assign o6 = (a % 8) + (a / 4) * 2;
  assign f = {{1'b0, a} > 9'h0ff, {4'b0, a} < 12'h100, 16'(a) == 16'h1ff};
endmodule
//@ inc_exprs - clk=2
module inc_exprs(input clk, input [7:0] d, output logic [7:0] a, b, c);
  int i; logic [7:0] x;
  always_ff @(posedge clk) begin x = d; a <= x++; b <= ++x; x += 3; x <<= 1; x ^= d; c <= x--; end
endmodule
//@ unbased - clk=2
module unbased(input clk, input [2:0] s, input [69:0] a, output [69:0] o, output [7:0] p, output q, output [7:0] r);
  assign o = s[0] ? '1 : a; assign p = s == '1 ? '0 : 'h5; assign q = a == '1; assign r = '1 >> s;
endmodule
//@ casts - clk=2
module casts(input clk, input [7:0] a, input signed [7:0] b, output [15:0] o1, o2, o3, output [3:0] o4, output signed [11:0] o5, output [15:0] o6);
  typedef logic signed [4:0] s5; typedef logic [10:0] u11;
  assign o1 = signed'(a); assign o2 = unsigned'(b); assign o3 = s5'(a); assign o4 = 4'(a + b); assign o5 = s5'(b) * s5'(a); assign o6 = u11'(b) + s5'(a);
endmodule
