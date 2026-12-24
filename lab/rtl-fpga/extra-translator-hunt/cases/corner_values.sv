//@ cv_div_min32 - clk=2
module cv_div_min32(input clk, input signed [31:0] a, b, output logic signed [31:0] q, r); assign q = a / b; assign r = a % b; endmodule
//@ cv_div_min64 - clk=2
module cv_div_min64(input clk, input signed [63:0] a, b, output logic signed [63:0] q, r); assign q = a / b; assign r = a % b; endmodule
//@ cv_div_min32_pick - clk=2
module cv_div_min32_pick(input clk, input m, n, input signed [31:0] a, output logic signed [31:0] q, r, output logic z);
  wire signed [31:0] x = m ? 32'sh8000_0000 : a, y = n ? -32'sd1 : 32'sd3;
  assign q = x / y; assign r = x % y; assign z = x / y == x;
endmodule
//@ cv_div_min_reg - clk=2
module cv_div_min_reg(input clk, input [1:0] m, output logic signed [31:0] q, output logic signed [63:0] w);
  logic signed [31:0] x, y; logic signed [63:0] c, d;
  always_ff @(posedge clk) begin x <= m[0] ? 32'sh8000_0000 : 32'sd100; y <= m[1] ? -1 : 7; c <= m[0] ? 64'sh8000_0000_0000_0000 : -64'sd9; d <= m[1] ? -64'sd1 : 64'sd2; q <= x / y; w <= c / d; end
endmodule
//@ cv_div_min8 - clk=2
module cv_div_min8(input clk, input signed [7:0] a, b, output logic signed [7:0] q, r, output logic signed [8:0] w); assign q = a / b; assign r = a % b; assign w = a / b; endmodule
//@ cv_div_min33 - clk=2
module cv_div_min33(input clk, input m, n, input signed [32:0] a, output logic signed [32:0] q, r); wire signed [32:0] x = m ? 33'sh1_0000_0000 : a, y = n ? -33'sd1 : 33'sd5; assign q = x / y; assign r = x % y; endmodule
//@ cv_div_min80 - clk=2
module cv_div_min80(input clk, input m, n, input signed [79:0] a, output logic signed [79:0] q, r); wire signed [79:0] x = m ? 80'sh8000_0000_0000_0000_0000 : a, y = n ? -80'sd1 : 80'sd5; assign q = x / y; assign r = x % y; endmodule
//@ cv_div_zero - clk=2
module cv_div_zero(input clk, input z, input signed [31:0] a, b, output logic signed [31:0] q, r); wire signed [31:0] y = z ? 0 : b; assign q = y == 0 ? 32'sd5 : a / y; assign r = y == 0 ? a : a % y; endmodule
//@ cv_countbits_96 - clk=2
module cv_countbits_96(input clk, input [95:0] a, output logic [7:0] n, z, both); assign n = $countbits(a, '1); assign z = $countbits(a, '0); assign both = $countbits(a, '0, '1); endmodule
//@ cv_countbits_64 - clk=2
module cv_countbits_64(input clk, input [63:0] a, output logic [7:0] n, z); assign n = $countbits(a, '1); assign z = $countbits(a, '0); endmodule
//@ cv_countbits_128 - clk=2
module cv_countbits_128(input clk, input [127:0] a, output logic [7:0] n, z); assign n = $countbits(a, '1); assign z = $countbits(a, '0); endmodule
//@ cv_countbits_100 - clk=2
module cv_countbits_100(input clk, input [99:0] a, output logic [7:0] n, z); assign n = $countbits(a, '1); assign z = $countbits(a, '0); endmodule
//@ cv_countbits_40 - clk=2
module cv_countbits_40(input clk, input [39:0] a, input c, output logic [7:0] n, z, v); assign n = $countbits(a, '1); assign z = $countbits(a, '0); assign v = $countbits(a, c); endmodule
//@ cv_countones_96 - clk=2
module cv_countones_96(input clk, input [95:0] a, output logic [7:0] n, output logic o, p); assign n = $countones(a); assign o = $onehot(a); assign p = $onehot0(a & {96{a[0]}}); endmodule
//@ cv_shift_33bit_amount - clk=2
module cv_shift_33bit_amount(input clk, input [7:0] a, output logic [7:0] l, r, output logic signed [7:0] s); assign l = a << 40'h1_0000_0001; assign r = a >> 40'h1_0000_0002; assign s = $signed(a) >>> 40'h1_0000_0003; endmodule
//@ cv_shift_33bit_late - clk=2
module cv_shift_33bit_late(input clk, input [7:0] a, output logic [7:0] l, r, output logic signed [7:0] s); typedef struct packed {logic [39:0] k; logic [7:0] v;} t; t x, y, z;
  assign x = {40'h1_0000_0001, a}, y = {40'h1_0000_0002, a}, z = {40'h1_0000_0003, a}; assign l = x.v << x.k; assign r = y.v >> y.k; assign s = $signed(z.v) >>> z.k;
endmodule
//@ cv_shift_33bit_wide - clk=2
module cv_shift_33bit_wide(input clk, input [79:0] a, output logic [79:0] l, r, output logic signed [79:0] s); logic [2:0][63:0] k; assign k[0] = 64'h1_0000_0001; assign k[1] = 64'h2_0000_0020; assign k[2] = 64'h8000_0000_0000_0003;
  assign l = a << k[0]; assign r = a >> k[1]; assign s = $signed(a) >>> k[2];
endmodule
//@ cv_shift_33bit_concat - clk=2
module cv_shift_33bit_concat(input clk, input [7:0] a, b, output logic [15:0] l, r); logic [39:0] k[2]; assign k[0] = 40'h1_0000_0004; assign k[1] = 40'h1_0000_0008; assign l = {a, b} << k[0]; assign r = {a, b} >> k[1]; endmodule
//@ cv_shift_33bit_sel - clk=2
module cv_shift_33bit_sel(input clk, input [31:0] a, output logic [7:0] l, r); logic [39:0] k[2]; assign k[0] = 40'h1_0000_0002; assign k[1] = 40'h1_0000_0003; assign l = a[19:12] << k[0]; assign r = a[23:16] >> k[1]; endmodule
//@ cv_shift_33bit_var - clk=2
module cv_shift_33bit_var(input clk, input h, input [2:0] n, input [7:0] a, output logic [7:0] l, r, output logic signed [7:0] s); wire [32:0] k = {h, 29'b0, n}; assign l = a << k; assign r = a >> k; assign s = $signed(a) >>> k; endmodule
//@ cv_shift_33bit_var_wide - clk=2
module cv_shift_33bit_var_wide(input clk, input h, input [6:0] n, input [99:0] a, output logic [99:0] l, r, output logic signed [99:0] s, output logic [39:0] m); wire [32:0] k = {h, 25'b0, n}; assign l = a << k; assign r = a >> k; assign s = $signed(a) >>> k; assign m = a[39:0] << k; endmodule
//@ cv_shift_65bit_var - clk=2
module cv_shift_65bit_var(input clk, input h, input [5:0] n, input [39:0] a, output logic [39:0] l, r, output logic signed [39:0] s); wire [69:0] k = {h, 63'b0, n}; assign l = a << k; assign r = a >> k; assign s = $signed(a) >>> k; endmodule
//@ cv_self_ashr - clk=2
module cv_self_ashr(input clk, input signed [7:0] a, output logic signed [7:0] x, y); wire signed [7:0] t; assign t = {a[7:4], t[7:4]} ; assign x = t >>> 2; wire signed [7:0] u = {a[0], u[7:1] >>> 0} ; assign y = u; endmodule
//@ cv_self_ashr_const - clk=2
module cv_self_ashr_const(input clk, input signed [7:0] a, output logic signed [7:0] x); wire signed [7:0] t; wire signed [7:0] s = t >>> 3; assign t = {a[7], a[6] ^ s[7], a[5] ^ s[6], a[4] ^ s[5], a[3] ^ s[4], a[2] ^ s[3], a[1:0]}; assign x = t; endmodule
//@ cv_concat_signed_shift - clk=2
module cv_concat_signed_shift(input clk, input signed [15:0] a, b, input [3:0] n, output logic [95:0] q, r); assign q = {a >>> n, b >>> n, 16'h1234, a >>> 3, b, a >>> n}; always_ff @(posedge clk) r <= {80'b0, a >>> n} | {b >>> 2, 80'b0}; endmodule
//@ cv_concat_signed_shift2 - clk=2
module cv_concat_signed_shift2(input clk, input signed [6:0] a, b, input [3:0] n, output logic [69:0] q, r); logic signed [6:0] m[2]; always_ff @(posedge clk) begin m[0] <= a; m[1] <= b; q <= {10{m[0] >>> n}}; r <= {m[1] >>> n, m[0] >>> 2, 49'b0, m[0] >>> n}; end endmodule
//@ cv_top_word_ones - clk=2
module cv_top_word_ones(input clk, input [6:0] i, input e, input [69:0] a, output logic [69:0] q, output logic z, output logic [95:0] w); always_ff @(posedge clk) begin q <= a; if (e) q[i % 67 +: 3] <= 3'b111; z <= &q; w <= {26'b0, q} + 96'd1; end endmodule
//@ cv_top_word_ones_comb - clk=2
module cv_top_word_ones_comb(input clk, input [6:0] i, input [69:0] a, output logic z, o, output logic [6:0] n); logic [69:0] t; always_comb begin t = a; t[i % 63 +: 7] = '1; z = t == {70{1'b1}}; o = |t[69:64]; n = $countones(t); end endmodule
//@ cv_case_over_const - clk=2
module cv_case_over_const(input clk, input [2:0] a, output logic p, q, r, s); wire [7:0] k = {5'b0, a}; assign p = k == 8'h23; assign q = k < 8'h40; assign r = k >= 8'd9; assign s = k != 8'h07; endmodule
//@ cv_xor_mask - clk=2
module cv_xor_mask(input clk, input [15:0] a, b, output logic p, q, output logic [15:0] r); assign p = |((a ^ 16'h1234) & 16'hff0f); assign q = |(a ^ b); assign r = 16'h0ff0 & (16'h5a5a ^ a); endmodule
//@ cv_mul_min - clk=2
module cv_mul_min(input clk, input m, n, input signed [31:0] a, output logic signed [31:0] q, output logic signed [63:0] w); wire signed [31:0] x = m ? 32'sh8000_0000 : a, y = n ? -1 : a; assign q = x * y; assign w = x * y; endmodule
//@ cv_neg_min - clk=2
module cv_neg_min(input clk, input m, input signed [31:0] a, output logic signed [31:0] q, output logic signed [63:0] w, output logic z); wire signed [31:0] x = m ? 32'sh8000_0000 : a; assign q = -x; assign w = -x; assign z = -x < 0; endmodule
//@ cv_div_cond_const - clk=2
module cv_div_cond_const(input clk, input m, n, output logic signed [31:0] q, r); wire signed [31:0] x = m ? 32'sh8000_0000 : 32'sd77; assign q = x / -32'sd1; assign r = 32'sh8000_0000 / (n ? -32'sd1 : 32'sd9); endmodule
//@ cv_div_cond_same - clk=2
module cv_div_cond_same(input clk, input m, output logic signed [31:0] q, r, output logic signed [63:0] w); wire signed [31:0] x = m ? 32'sh8000_0000 : 32'sd77, y = m ? -32'sd1 : 32'sd3; assign q = x / y; assign r = x % y; assign w = (m ? 64'sh8000_0000_0000_0000 : 64'sd5) / (m ? -64'sd1 : 64'sd2); endmodule
//@ cv_div_if - clk=2
module cv_div_if(input clk, input m, input signed [31:0] a, output logic signed [31:0] q, r); logic signed [31:0] x, y;
  always_comb begin if (m) begin x = 32'sh8000_0000; y = -1; end else begin x = a; y = 3; end q = x / y; end
  always_ff @(posedge clk) if (m) begin logic signed [31:0] u, v; u = 32'sh8000_0000; v = -1; r <= u / v; end
endmodule
//@ cv_div_table - clk=2
module cv_div_table(input clk, input [2:0] s, output logic signed [31:0] q); logic signed [31:0] x; always_comb begin case (s) 0: x = 5; 1: x = 32'sh8000_0000; 2: x = -7; 3: x = 32'sh7fff_ffff; default: x = 1; endcase q = x / -1; end endmodule
//@ cv_div_loop - clk=2
module cv_div_loop(input clk, input [3:0] s, output logic signed [31:0] q); logic signed [31:0] t[16]; always_comb for (int i = 0; i < 16; i++) t[i] = (32'sh8000_0000 + i) / (i - 1); assign q = t[s]; endmodule
//@ cv_div_field - clk=2
module cv_div_field(input clk, input [31:0] a, output logic signed [31:0] q, output logic signed [63:0] w); typedef struct packed {logic signed [31:0] n; logic signed [31:0] d;} t; t v; assign v.n = 32'sh8000_0000; assign v.d = -1; assign q = (v.n / v.d) ^ a; logic signed [63:0] m[2]; assign m[0] = 64'sh8000_0000_0000_0000; assign m[1] = -1; assign w = m[0] / m[1]; endmodule
//@ cv_div_neg_arg - clk=2
module cv_div_neg_arg(input clk, input signed [31:0] a, input m, output logic signed [31:0] q); wire signed [31:0] x = m ? 32'sh8000_0000 : a; assign q = x / -32'sd1; endmodule
//@ cv_div_wide_ctx - clk=2
module cv_div_wide_ctx(input clk, input m, input signed [31:0] a, output logic signed [32:0] q, output logic signed [63:0] w, output logic signed [79:0] v); wire signed [31:0] x = m ? 32'sh8000_0000 : a, y = m ? -1 : 3; assign q = x / y; assign w = x / y; assign v = x / y; endmodule
