//@ e_sel_top - clk=2
module e_sel_top(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ({28'b0,m[0][7:4]} - {28'b0,m[1][7:4]}) >> 2;
endmodule
//@ e_shl - clk=2
module e_shl(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (({24'b0,m[0]} << 2) - ({24'b0,m[1]} << 2)) >> 1;
endmodule
//@ e_cat - clk=2
module e_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ({16'b0,m[0],m[1]} - {16'b0,m[2],m[3]}) >> 1;
endmodule
//@ e_cat_low - clk=2
module e_cat_low(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ({m[0],24'b0} - {24'b0,m[2]}) >> 1;
endmodule
//@ e_neg_sel - clk=2
module e_neg_sel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (-{28'b0,m[0][7:4]}) >> 1;
endmodule
//@ e_not_cat - clk=2
module e_not_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (~{16'b0,m[0],m[1]}) >> 3;
endmodule
//@ e_mux_mix - clk=2
module e_mux_mix(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (k[0] ? 32'(m[0]) - 32'(m[1]) : k) >> 1;
endmodule
//@ e_mux_zero - clk=2
module e_mux_zero(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (k[0] ? 32'(m[0]) - 32'(m[1]) : 32'd0) >> 1;
endmodule
//@ e_mux_elems - clk=2
module e_mux_elems(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(k[0] ? m[0] : m[1]) - 32'(m[2])) >> 1;
endmodule
//@ e_elem_shr - clk=2
module e_elem_shr(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0] >> 1) - 32'(m[1] >> 2)) >> 3;
endmodule
//@ e_elem_not - clk=2
module e_elem_not(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'(8'(~m[1]))) >> 3;
endmodule
//@ e_elem_xor - clk=2
module e_elem_xor(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0] ^ m[1]) - 32'(m[2] | m[3])) >> 3;
endmodule
//@ e_elem_bit - clk=2
module e_elem_bit(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0][7]) - 32'(m[1][7])) >> 3;
endmodule
//@ e_cmp_diff - clk=2
module e_cmp_diff(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0] < m[1]) - 32'(m[2] < m[3])) >> 1;
endmodule
//@ e_onehot - clk=2
module e_onehot(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'($onehot(m[0])) - 32'($onehot0(m[1]))) >> 1;
endmodule
//@ e_redxor - clk=2
module e_redxor(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(^m[0]) - 32'(^m[1])) >> 1;
endmodule
//@ e_countones - clk=2
module e_countones(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ($countones(m[0]) - $countones(m[1])) >> 1;
endmodule
//@ e_andnot - clk=2
module e_andnot(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(!m[0]) - 32'(m[1] && m[2])) >> 1;
endmodule
//@ e_add_const - clk=2
module e_add_const(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'd200) >> 1;
endmodule
//@ e_sel_of_diff - clk=2
module e_sel_of_diff(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 32'((32'(m[0]) - 32'(m[1])) >> 28);
endmodule
//@ e_div3 - clk=2
module e_div3(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'(m[1])) / 3;
endmodule
//@ e_mod8 - clk=2
module e_mod8(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'(m[1])) % 8;
endmodule
//@ e_shr_var - clk=2
module e_shr_var(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'(m[1])) >> k[4:0];
endmodule
//@ e_shr_var_wide - clk=2
module e_shr_var_wide(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'(m[1])) >> k[6:0];
endmodule
//@ e_shr_or - clk=2
module e_shr_or(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ((32'(m[0]) - 32'(m[1])) >> 4) | ((32'(m[2]) - 32'(m[3])) >> 5);
endmodule
//@ e_shl_shr - clk=2
module e_shl_shr(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ((32'(m[0]) - 32'(m[1])) << 4) >> 8;
endmodule
//@ e_rot - clk=2
module e_rot(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ((32'(m[0]) - 32'(m[1])) << 4) | ((32'(m[0]) - 32'(m[1])) >> 28);
endmodule
//@ e_wide_eq - clk=2
module e_wide_eq(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'({k,k,k} == {3{24'b0,m[0]}}) - 32'({k,k,k} != {k,k,k})) >> 1;
endmodule
//@ e_wide_lt - clk=2
module e_wide_lt(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'({k,k,k} < {3{24'b0,m[0]}}) - 32'({k,k,k} > 96'd77)) >> 1;
endmodule
//@ e_signed_lt - clk=2
module e_signed_lt(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'($signed(m[0]) < $signed(m[1])) - 32'($signed(m[2]) < 0)) >> 1;
endmodule
//@ e_redor_wide - clk=2
module e_redor_wide(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(|{k,k,k}) - 32'(m[0] == m[1])) >> 1;
endmodule
//@ e_shr_shr - clk=2
module e_shr_shr(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ((32'(m[0]) - 32'(m[1])) >> 2) >> 3;
endmodule
//@ e_add_after - clk=2
module e_add_after(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ((32'(m[0]) - 32'(m[1])) >> 2) + 32'(m[2]);
endmodule
//@ e_lt_cat - clk=2
module e_lt_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ({16'b0,m[0],m[1]} - {16'b0,m[2],m[3]}) < 32'(m[0]);
endmodule
//@ e_lt_shl - clk=2
module e_lt_shl(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = ((32'(m[0]) << 2) - (32'(m[1]) << 1)) < 32'(m[2]);
endmodule
//@ e_gt_sel - clk=2
module e_gt_sel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0][7:4]) - 32'(m[1][7:4])) > 32'(m[2][7:4]);
endmodule
//@ e_gte_mux - clk=2
module e_gte_mux(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2])) >= 32'(m[3]);
endmodule
//@ e_lt_two - clk=2
module e_lt_two(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'(m[1])) < (32'(m[2]) - 32'(m[3]));
endmodule
//@ e_lt_const - clk=2
module e_lt_const(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'(m[1])) < 32'd9;
endmodule
//@ e_lt_zero_diff - clk=2
module e_lt_zero_diff(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = (32'(m[0]) - 32'(m[1])) >= 32'(m[0]);
endmodule
//@ e_eq64 - clk=2
module e_eq64(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 64'(32'(m[0]) - 32'(m[1])) == {32'b0, k};
endmodule
//@ e_lt64 - clk=2
module e_lt64(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 64'(32'(m[0]) - 32'(m[1])) < 64'(k);
endmodule
//@ e_ext64 - clk=2
module e_ext64(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 64'(32'(m[0]) - 32'(m[1]));
endmodule
//@ e_ext64_cat - clk=2
module e_ext64_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {32'(m[0]) - 32'(m[1]), 32'(m[2]) - 32'(m[3])};
endmodule
//@ e_ext64_add - clk=2
module e_ext64_add(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 64'(32'(m[0]) - 32'(m[1])) + 64'(k);
endmodule
//@ e_ext40_not - clk=2
module e_ext40_not(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [39:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {8'h0, ~32'(m[0])};
endmodule
//@ e_ext40_shl - clk=2
module e_ext40_shl(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [39:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {~32'(m[0]), 8'h0};
endmodule
//@ e_wide_cat - clk=2
module e_wide_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [95:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {32'(m[0]) - 32'(m[1]), k, ~32'(m[2])};
endmodule
//@ e_ext_mul64 - clk=2
module e_ext_mul64(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = 64'(32'(m[0]) - 32'(m[1])) * 64'(k);
endmodule
//@ e_ext_cat_bits - clk=2
module e_ext_cat_bits(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [44:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {m[3][4:0], 32'(m[0]) - 32'(m[1]), m[2]};
endmodule
//@ e_rep - clk=2
module e_rep(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {2{32'(m[0]) - 32'(m[1])}};
endmodule
//@ w_d_lt - clk=2
module w_d_lt(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w < 32'(m[2]);
endmodule
//@ w_d_ltw - clk=2
module w_d_ltw(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  wire [31:0] v = 32'(m[3]) - 32'(m[2]);
  assign q = w < v;
endmodule
//@ w_d_sel - clk=2
module w_d_sel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [27:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w[31:4];
endmodule
//@ w_d_sel_hi - clk=2
module w_d_sel_hi(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w[31:28];
endmodule
//@ w_d_bit - clk=2
module w_d_bit(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w[31];
endmodule
//@ w_d_var - clk=2
module w_d_var(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w >> k[4:0];
endmodule
//@ w_d_ext - clk=2
module w_d_ext(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = 64'(w);
endmodule
//@ w_d_cat - clk=2
module w_d_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = {w, k};
endmodule
//@ w_d_catsel - clk=2
module w_d_catsel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = {4'h0, w[31:4]};
endmodule
//@ w_d_mod - clk=2
module w_d_mod(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w % 32'd16;
endmodule
//@ w_d_shift - clk=2
module w_d_shift(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w >> 1;
endmodule
//@ w_d_selvar - clk=2
module w_d_selvar(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w[k[4:0] +: 4];
endmodule
//@ w_d_signed - clk=2
module w_d_signed(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = $signed(w) >>> 2;
endmodule
//@ w_d_eq - clk=2
module w_d_eq(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0]) - 32'(m[1]);
  assign q = w >> 28 == 32'hf;
endmodule
//@ w_n_lt - clk=2
module w_n_lt(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w < 32'(m[2]);
endmodule
//@ w_n_ltw - clk=2
module w_n_ltw(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  wire [31:0] v = 32'(m[3]) - 32'(m[2]);
  assign q = w < v;
endmodule
//@ w_n_sel - clk=2
module w_n_sel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [27:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w[31:4];
endmodule
//@ w_n_sel_hi - clk=2
module w_n_sel_hi(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w[31:28];
endmodule
//@ w_n_bit - clk=2
module w_n_bit(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w[31];
endmodule
//@ w_n_var - clk=2
module w_n_var(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w >> k[4:0];
endmodule
//@ w_n_ext - clk=2
module w_n_ext(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = 64'(w);
endmodule
//@ w_n_cat - clk=2
module w_n_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = {w, k};
endmodule
//@ w_n_catsel - clk=2
module w_n_catsel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = {4'h0, w[31:4]};
endmodule
//@ w_n_mod - clk=2
module w_n_mod(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w % 32'd16;
endmodule
//@ w_n_shift - clk=2
module w_n_shift(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w >> 1;
endmodule
//@ w_n_selvar - clk=2
module w_n_selvar(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w[k[4:0] +: 4];
endmodule
//@ w_n_signed - clk=2
module w_n_signed(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = $signed(w) >>> 2;
endmodule
//@ w_n_eq - clk=2
module w_n_eq(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = ~32'(m[0]);
  assign q = w >> 28 == 32'hf;
endmodule
//@ w_c_lt - clk=2
module w_c_lt(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w < 32'(m[2]);
endmodule
//@ w_c_ltw - clk=2
module w_c_ltw(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  wire [31:0] v = 32'(m[3]) - 32'(m[2]);
  assign q = w < v;
endmodule
//@ w_c_sel - clk=2
module w_c_sel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [27:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w[31:4];
endmodule
//@ w_c_sel_hi - clk=2
module w_c_sel_hi(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w[31:28];
endmodule
//@ w_c_bit - clk=2
module w_c_bit(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w[31];
endmodule
//@ w_c_var - clk=2
module w_c_var(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w >> k[4:0];
endmodule
//@ w_c_ext - clk=2
module w_c_ext(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = 64'(w);
endmodule
//@ w_c_cat - clk=2
module w_c_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = {w, k};
endmodule
//@ w_c_catsel - clk=2
module w_c_catsel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = {4'h0, w[31:4]};
endmodule
//@ w_c_mod - clk=2
module w_c_mod(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w % 32'd16;
endmodule
//@ w_c_shift - clk=2
module w_c_shift(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w >> 1;
endmodule
//@ w_c_selvar - clk=2
module w_c_selvar(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w[k[4:0] +: 4];
endmodule
//@ w_c_signed - clk=2
module w_c_signed(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = $signed(w) >>> 2;
endmodule
//@ w_c_eq - clk=2
module w_c_eq(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = 32'(m[0] < m[1]) - 32'(m[2] < m[3]);
  assign q = w >> 28 == 32'hf;
endmodule
//@ w_x_lt - clk=2
module w_x_lt(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w < 32'(m[2]);
endmodule
//@ w_x_ltw - clk=2
module w_x_ltw(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  wire [31:0] v = 32'(m[3]) - 32'(m[2]);
  assign q = w < v;
endmodule
//@ w_x_sel - clk=2
module w_x_sel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [27:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w[31:4];
endmodule
//@ w_x_sel_hi - clk=2
module w_x_sel_hi(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w[31:28];
endmodule
//@ w_x_bit - clk=2
module w_x_bit(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w[31];
endmodule
//@ w_x_var - clk=2
module w_x_var(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w >> k[4:0];
endmodule
//@ w_x_ext - clk=2
module w_x_ext(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = 64'(w);
endmodule
//@ w_x_cat - clk=2
module w_x_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [63:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = {w, k};
endmodule
//@ w_x_catsel - clk=2
module w_x_catsel(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = {4'h0, w[31:4]};
endmodule
//@ w_x_mod - clk=2
module w_x_mod(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w % 32'd16;
endmodule
//@ w_x_shift - clk=2
module w_x_shift(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w >> 1;
endmodule
//@ w_x_selvar - clk=2
module w_x_selvar(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [3:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w[k[4:0] +: 4];
endmodule
//@ w_x_signed - clk=2
module w_x_signed(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [31:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = $signed(w) >>> 2;
endmodule
//@ w_x_eq - clk=2
module w_x_eq(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [0:0] q);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) if (we) m[a] <= d;
  wire [31:0] w = k[0] ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]);
  assign q = w >> 28 == 32'hf;
endmodule
