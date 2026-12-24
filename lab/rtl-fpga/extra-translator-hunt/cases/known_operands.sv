//@ ko_div_zero - clk=2
module ko_div_zero(input clk, input m, input [31:0] c, output logic [31:0] q, r, output logic signed [31:0] s, t); logic [31:0] a, b; always_comb begin a = 32'd77; b = 0; q = c; r = c; s = c; t = c; if (m) begin q = a / b; r = a % b; s = $signed(a) / $signed(b); t = $signed(a) % $signed(b); end end endmodule
//@ ko_div_zero_wide - clk=2
module ko_div_zero_wide(input clk, input m, input [79:0] c, output logic [79:0] q, r, output logic signed [79:0] s, t); logic [79:0] a, b; always_comb begin a = 80'h77_0000_0000_0000; b = 0; q = c; r = c; s = c; t = c; if (m) begin q = a / b; r = a % b; s = $signed(a) / $signed(b); t = $signed(a) % $signed(b); end end endmodule
//@ ko_div_zero_num - clk=2
module ko_div_zero_num(input clk, input [31:0] c, output logic [31:0] q, r, output logic z); logic [31:0] b; always_comb begin b = 0; q = c / b; r = c % b; z = c / b == c % b; end endmodule
//@ ko_mod_min - clk=2
module ko_mod_min(input clk, input m, output logic signed [31:0] q, output logic signed [63:0] w); logic signed [31:0] a, b; logic signed [63:0] c, d; always_comb begin a = 32'sh8000_0000; b = -1; c = 64'sh8000_0000_0000_0000; d = -1; q = 5; w = 6; if (m) begin q = a % b; w = c % d; end end endmodule
//@ ko_div_min_80 - clk=2
module ko_div_min_80(input clk, input m, output logic signed [79:0] w); logic signed [79:0] c, d; always_comb begin c = 80'sh8000_0000_0000_0000_0000; d = -1; w = 6; if (m) w = c / d; end endmodule
//@ ko_div_signs - clk=2
module ko_div_signs(input clk, input m, output logic signed [15:0] q, r, s, t, output logic signed [39:0] u, v); logic signed [15:0] a, b; logic signed [39:0] c, d; always_comb begin a = -16'sd77; b = 16'sd10; c = -40'sd1000000000007; c = -40'sd500000000007; d = 40'sd13; {q, r, s, t, u, v} = '1; if (m) begin q = a / b; r = a % b; s = (-a) / (-b); t = (-a) % (-b); u = c / d; v = c % (-d); end end endmodule
//@ ko_pow_neg - clk=2
module ko_pow_neg(input clk, input m, output logic signed [31:0] q, r, s, t, u, v); logic signed [31:0] a, b, c, z; always_comb begin a = -1; b = -3; c = 5; z = 0; {q, r, s, t, u, v} = '1; if (m) begin q = a ** b; r = c ** b; s = z ** b; t = z ** z; u = a ** (b + 1); v = (-c) ** 3; end end endmodule
//@ ko_pow_unsigned - clk=2
module ko_pow_unsigned(input clk, input m, output logic [31:0] q, r, output logic [63:0] w, output logic [79:0] x); logic [31:0] a, b; logic [63:0] c; logic [79:0] d; always_comb begin a = 3; b = 32'hffff_fffd; c = 7; d = 11; q = 1; r = 1; w = 1; x = 1; if (m) begin q = a ** b; r = b ** a; w = c ** 8'd41; x = d ** 8'd33; end end endmodule
//@ ko_pow_var_exp - clk=2
module ko_pow_var_exp(input clk, input signed [3:0] e, output logic signed [31:0] q, r, s, t); logic signed [31:0] a, b, z, o; always_comb begin a = -1; b = 2; z = 0; o = 1; q = a ** e; r = b ** e; s = z ** e; t = o ** e; end endmodule
//@ ko_shift_big - clk=2
module ko_shift_big(input clk, input m, input signed [31:0] a, output logic signed [31:0] q, r, s, output logic signed [79:0] w); logic [39:0] n; logic [5:0] k; logic signed [79:0] c; always_comb begin n = 40'd32; k = 6'd40; c = {{48{a[31]}}, a}; q = a; r = a; s = a; w = c; if (m) begin q = a << n; r = a >>> k; s = a >> n; w = c >>> 7'd100; end end endmodule
//@ ko_index_over - clk=2
module ko_index_over(input clk, input m, input [7:0] a, output logic [7:0] q, r, output logic b); logic [7:0] t[5]; logic [2:0] i; logic [4:0] v; logic [3:0] j; always_comb begin for (int k = 0; k < 5; k++) t[k] = a + k; v = a[4:0]; i = 3'd6; j = 4'd9; q = 1; r = 2; b = 0; if (m) begin q = t[i]; b = v[j]; t[i] = 8'hff; r = t[4] ^ t[0]; end end endmodule
//@ ko_index_reg - clk=2
module ko_index_reg(input clk, input m, input [7:0] a, output logic [7:0] q, r); logic [7:0] t[5]; always_ff @(posedge clk) begin automatic logic [2:0] i = 3'd7; t[a[1:0]] <= a; if (m) begin t[i] <= 8'h55; q <= t[i]; end else q <= t[4] ^ t[a[1:0]]; r <= t[4]; end endmodule
//@ ko_part_over - clk=2
module ko_part_over(input clk, input m, input [15:0] a, output logic [7:0] q, r, output logic [15:0] w); logic [4:0] i; logic signed [4:0] n; always_comb begin i = 5'd12; n = -5'sd3; q = 0; r = 0; w = a; if (m) begin q = a[i +: 8]; r = a[n +: 8]; w[i +: 8] = 8'hff; w[n +: 8] = 8'h00; end end endmodule
//@ ko_part_over_reg - clk=2
module ko_part_over_reg(input clk, input m, input [15:0] a, output logic [7:0] q, output logic [15:0] w); always_ff @(posedge clk) begin automatic logic [4:0] i = 5'd12; w <= a; if (m) begin q <= a[i +: 8]; w[i +: 8] <= 8'hff; end end endmodule
//@ ko_loop_index - clk=2
module ko_loop_index(input clk, input [7:0] a, output logic [9:0] q, output logic [11:0] w); always_comb begin w = 0; for (int i = 0; i < 10; i++) begin q[i] = a[i % 8] ^ (i > 7); if (i < 9) w[i + 4] = a[i[2:0]]; end end endmodule
//@ ko_onehot_const - clk=2
module ko_onehot_const(input clk, input m, output logic [7:0] q, output logic [5:0] n); logic [39:0] a; logic [39:0] z; always_comb begin a = 40'h80_0000_0001; z = 0; q = 0; n = 0; if (m) begin q = {$onehot(a), $onehot0(a), $onehot(z), $onehot0(z), ^a, &a, |a, $onehot(a[39:1])}; n = $countones(a) + $clog2(a[39:0]); end end endmodule
//@ ko_clog2 - clk=2
module ko_clog2(input clk, input m, input [7:0] a, output logic [31:0] q, r, s); logic [31:0] z, o, b; always_comb begin z = 0; o = 1; b = 32'hffff_ffff; q = 9; r = 9; if (m) begin q = $clog2(z) + $clog2(b); r = $clog2(o) + $clog2(33); end s = $clog2(a); end endmodule
//@ ko_mul_signed - clk=2
module ko_mul_signed(input clk, input m, output logic signed [31:0] q, output logic signed [63:0] w, output logic signed [79:0] x); logic signed [31:0] a, b; always_comb begin a = 32'sh8000_0000; b = -1; q = 0; w = 0; x = 0; if (m) begin q = a * b; w = a * b; x = a * b * 3; end end endmodule
//@ ko_cmp_mixed - clk=2
module ko_cmp_mixed(input clk, input m, input signed [7:0] a, output logic [7:0] q); logic signed [7:0] n; logic [7:0] u; always_comb begin n = -8'sd1; u = 8'd1; q = 0; if (m) q = {n < u, $signed(n) < $signed(u), n < a, a < u, n > 0, n == 8'hff, $signed(u) > n, 16'(n) == 16'hffff}; end endmodule
//@ ko_extend - clk=2
module ko_extend(input clk, input m, output logic signed [39:0] q, r, output logic [79:0] w); logic signed [7:0] n; logic [7:0] u; always_comb begin n = -8'sd2; u = 8'hfe; q = 0; r = 0; w = 0; if (m) begin q = n; r = $signed(u); w = {n, 64'(n), 8'(n >>> 1)}; end end endmodule
//@ ko_replicate - clk=2
module ko_replicate(input clk, input m, output logic [95:0] q, output logic [6:0] r); logic [2:0] n; logic b; always_comb begin n = 3'b101; b = 1; q = 0; r = 0; if (m) begin q = {32{n}}; r = {7{b}} & {n, 4'b1010}; end end endmodule
//@ ko_ternary_x - clk=2
module ko_ternary_x(input clk, input m, input [7:0] a, output logic [7:0] q); logic [3:0] s; always_comb begin s = 4'b1x0z; q = a; if (m) q = s[0] ? 8'h11 : s[3] ? a + 1 : 8'h22; end endmodule
//@ ko_func_args - clk=2
module ko_func_args(input clk, input m, input signed [31:0] a, output logic signed [31:0] q, r, s);
  function automatic signed [31:0] f(input signed [31:0] x, y, input [5:0] n); f = (x % y) + (x >>> n) + (x / y); endfunction
  always_comb begin q = f(-32'sd1000, 32'sd7, 6'd33); r = m ? f(32'sd5, -32'sd2, 6'd0) : f(a, 32'sd3, 6'd2); s = f(32'sh8000_0000, 32'sd1, 6'd31); end
endmodule
//@ ko_div_by_one - clk=2
module ko_div_by_one(input clk, input signed [31:0] a, input [31:0] u, output logic signed [31:0] q, r, s, output logic [31:0] v, w); logic signed [31:0] o, n, e; always_comb begin o = 1; n = -1; e = 8; q = a / o; r = a / n; s = a / e; v = u / $unsigned(e); w = u % $unsigned(e); end endmodule
//@ ko_mod_pow2 - clk=2
module ko_mod_pow2(input clk, input signed [15:0] a, output logic signed [15:0] q, r, s, output logic [79:0] w, x); logic signed [15:0] e; logic [79:0] k; always_comb begin e = 16; k = 80'd1 << 70; q = a % e; r = a / e; s = a % -e; w = {5{a}} / k; x = {5{a}} % k; end endmodule
