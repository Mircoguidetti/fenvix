//@ lc_shr - clk=2
module lc_shr(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = a[31:0] >> n;
endmodule
//@ lc_shl - clk=2
module lc_shl(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = a[31:0] << n;
endmodule
//@ lc_sra - clk=2
module lc_sra(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = $signed(a[31:0]) >>> n;
endmodule
//@ lc_shr_sel - clk=2
module lc_shr_sel(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = a[40:9] >> n;
endmodule
//@ lc_shl_sel - clk=2
module lc_shl_sel(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = a[40:9] << n;
endmodule
//@ lc_shr_cat - clk=2
module lc_shr_cat(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = {a[31:0], b[31:0]} >> n;
endmodule
//@ lc_shl_cat - clk=2
module lc_shl_cat(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = {a[31:0], b[31:0]} << n;
endmodule
//@ lc_shr_mux - clk=2
module lc_shr_mux(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = (c ? a : b) >> n;
endmodule
//@ lc_shr_wide - clk=2
module lc_shr_wide(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [99:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = w >> n;
endmodule
//@ lc_shl_wide - clk=2
module lc_shl_wide(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [99:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = w << n;
endmodule
//@ lc_sra_wide - clk=2
module lc_sra_wide(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [99:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = $signed(w) >>> n;
endmodule
//@ lc_sra64 - clk=2
module lc_sra64(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = $signed(a) >>> n;
endmodule
//@ lc_shr_shr - clk=2
module lc_shr_shr(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = (a >> n) >> s;
endmodule
//@ lc_shr_sum - clk=2
module lc_shr_sum(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = (a >> s) >> n;
endmodule
//@ lc_shr_op - clk=2
module lc_shr_op(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = (a + b) >> n;
endmodule
//@ lc_shl_op - clk=2
module lc_shl_op(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = (a + b) << n;
endmodule
//@ lc_shr_cat3 - clk=2
module lc_shr_cat3(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [47:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = {a[15:0], b[31:0]} >> n;
endmodule
//@ lc_msb - clk=2
module lc_msb(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h1_0000_001f ^ zero[39:0];
  assign q = {32{(a[31:0] >> m) == 32'd1}};
endmodule
//@ lc_part - clk=2
module lc_part(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = 32'(w >> n);
endmodule
//@ lc_amount_big - clk=2
module lc_amount_big(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [63:0] m = 64'hffff_ffff_0000_0008 ^ zero;
  assign q = a >> m;
endmodule
//@ lc_amount_wide - clk=2
module lc_amount_wide(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [99:0] m = 100'h1_0000_0000_0000_0000_0008 ^ {36'b0, zero};
  assign q = a >> m;
endmodule
//@ lc_amount_wide_l - clk=2
module lc_amount_wide_l(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [99:0] m = 100'h1_0000_0000_0000_0000_0008 ^ {36'b0, zero};
  assign q = a[40:0] << m;
endmodule
//@ lc_shift_width - clk=2
module lc_shift_width(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = 6'd32 ^ zero[5:0];
  assign q = a[31:0] >> m;
endmodule
//@ lc_shift_width_l - clk=2
module lc_shift_width_l(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = 6'd32 ^ zero[5:0];
  assign q = a[40:9] << m;
endmodule
//@ lc_sra_width - clk=2
module lc_sra_width(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = 6'd32 ^ zero[5:0];
  assign q = $signed(a[31:0]) >>> m;
endmodule
//@ lc_sra_over - clk=2
module lc_sra_over(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = 6'd45 ^ zero[5:0];
  assign q = $signed(a[31:0]) >>> m;
endmodule
//@ lc_shift_sel_all - clk=2
module lc_shift_sel_all(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = 6'd33 ^ zero[5:0];
  assign q = a[40:9] >> m;
endmodule
//@ lc_pow2 - clk=2
module lc_pow2(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [63:0] m = 64'd2 ^ zero;
  assign q = m ** s;
endmodule
//@ lc_pow2_wide - clk=2
module lc_pow2_wide(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [99:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [99:0] m = 100'd2 ^ {36'b0, zero};
  assign q = m ** s;
endmodule
//@ lc_pow2_32 - clk=2
module lc_pow2_32(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [31:0] m = 32'd2 ^ zero[31:0];
  assign q = m ** s;
endmodule
//@ lc_pow2_40 - clk=2
module lc_pow2_40(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'd2 ^ zero[39:0];
  assign q = m ** s;
endmodule
//@ lc_pow_one - clk=2
module lc_pow_one(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'd1 ^ zero[39:0];
  assign q = m ** s;
endmodule
//@ lc_pow_exp0 - clk=2
module lc_pow_exp0(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = zero[5:0];
  assign q = a[39:0] ** m;
endmodule
//@ lc_pow_exp1 - clk=2
module lc_pow_exp1(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = 6'd1 ^ zero[5:0];
  assign q = a[39:0] ** m;
endmodule
//@ lc_div_pow - clk=2
module lc_div_pow(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h10 ^ zero[39:0];
  assign q = a[39:0] / m;
endmodule
//@ lc_mod_pow - clk=2
module lc_mod_pow(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h10 ^ zero[39:0];
  assign q = a[39:0] % m;
endmodule
//@ lc_div_one - clk=2
module lc_div_one(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h1 ^ zero[39:0];
  assign q = a[39:0] / m;
endmodule
//@ lc_mul_pow - clk=2
module lc_mul_pow(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h10 ^ zero[39:0];
  assign q = a[39:0] * m;
endmodule
//@ lc_mul_pow_wide - clk=2
module lc_mul_pow_wide(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [99:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [99:0] m = 100'h10_0000_0000 ^ {36'b0, zero};
  assign q = w * m;
endmodule
//@ lc_div_pow_wide - clk=2
module lc_div_pow_wide(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [99:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [99:0] m = 100'h10_0000_0000 ^ {36'b0, zero};
  assign q = w / m;
endmodule
//@ lc_mod_pow_wide - clk=2
module lc_mod_pow_wide(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [99:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [99:0] m = 100'h10_0000_0000 ^ {36'b0, zero};
  assign q = w % m;
endmodule
//@ lc_sdiv - clk=2
module lc_sdiv(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire signed [39:0] m = 40'h10 ^ zero[39:0];
  assign q = $signed(a[39:0]) / m;
endmodule
//@ lc_smod - clk=2
module lc_smod(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire signed [39:0] m = 40'h10 ^ zero[39:0];
  assign q = $signed(a[39:0]) % m;
endmodule
//@ lc_sdiv_neg - clk=2
module lc_sdiv_neg(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire signed [39:0] m = 40'hff_ffff_fff0 ^ zero[39:0];
  assign q = $signed(a[39:0]) / m;
endmodule
//@ lc_cmp - clk=2
module lc_cmp(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [5:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [63:0] m = 64'h8000_0000_0000_0000 ^ zero;
  assign q = {a < m, a >= m, $signed(a) < $signed(m), a[31:0] > m[31:0], {8'b0, a[7:0]} < m[63:48], {8'b0, a[7:0]} == m[63:48]};
endmodule
//@ lc_cmp_ones - clk=2
module lc_cmp_ones(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [4:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [63:0] m = ~zero;
  assign q = {a <= m, a > m, a == m, $signed(a) > $signed(m), {8'b0, a[7:0]} < m[15:0]};
endmodule
//@ lc_masks - clk=2
module lc_masks(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [63:0] m = 64'h00ff_0f00_ffff_0001 ^ zero;
  assign q = ((a & m) | (b & ~m)) + ({64{c}} & zero);
endmodule
//@ lc_cat_masks - clk=2
module lc_cat_masks(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = {a[7:0] & zero[7:0], b[55:0] | ~zero[55:0]} ^ {b[31:0], zero[31:0]};
endmodule
//@ lc_red - clk=2
module lc_red(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [5:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  assign q = {^{a[7:0], zero[7:0]}, &{a[7:0], ~zero[7:0]}, |{a[7:0], zero[7:0]}, &{a[7:0], zero[7:0]}, |{a[7:0], ~zero[7:0]}, ^{a[7:0], ~zero[6:0]}};
endmodule
//@ lc_index - clk=2
module lc_index(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [7:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = 6'd17 ^ zero[5:0];
  assign q = w[{1'b0, m} +: 8];
endmodule
//@ lc_index_past - clk=2
module lc_index_past(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [7:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [5:0] m = 6'd60 ^ zero[5:0];
  assign q = b[m +: 8];
endmodule
//@ lc_mux_const - clk=2
module lc_mux_const(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [7:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [63:0] m = 64'h55 ^ zero;
  assign q = (c ? m[7:0] : zero[7:0]) + (zero[0] ? a[7:0] : b[7:0]);
endmodule
//@ lc_neg - clk=2
module lc_neg(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h1 ^ zero[39:0];
  assign q = -(m) + ~m;
endmodule
//@ lc_sext - clk=2
module lc_sext(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h80_0000_0080 ^ zero[39:0];
  assign q = 64'($signed(m)) + 64'($signed(m[7:0]));
endmodule
//@ lc_rep - clk=2
module lc_rep(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [59:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [11:0] m = 12'habc ^ zero[11:0];
  assign q = {5{m}};
endmodule
//@ lc_stream - clk=2
module lc_stream(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [39:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h12_3456_789a ^ zero[39:0];
  assign q = {<<8{m}};
endmodule
//@ lc_ones - clk=2
module lc_ones(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [31:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [39:0] m = 40'h80_0000_0080 ^ zero[39:0];
  assign q = $countones(m) + $clog2(m);
endmodule
//@ lc_smul - clk=2
module lc_smul(input clk, input [63:0] a, b, input [99:0] w, input c, input [5:0] s, output [63:0] q);
  wire [63:0] a2 = a; wire [63:0] zero = a ^ a2;   // zero, but only later passes see it
  wire [39:0] n = 40'h1_0000_0003 ^ zero[39:0];
  wire [31:0] m = 32'hffff_ffff ^ zero[31:0];
  assign q = $signed(a[31:0]) * $signed(m);
endmodule
