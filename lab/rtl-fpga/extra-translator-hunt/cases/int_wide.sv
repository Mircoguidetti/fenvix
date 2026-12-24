//@ iw_cat - clk=2
module iw_cat(input clk, input we, input [1:0] a, input [7:0] d, input [31:0] k, output [103:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {k, k, 32'(m[0]) - 32'(m[1]), 8'h5};
endmodule
//@ iw_cat_not - clk=2
module iw_cat_not(input clk, input [7:0] a, b, input [40:0] k, output [80:0] q);
  assign q = {k, ~32'(a == b), 8'h5};
endmodule
//@ iw_cat_neg - clk=2
module iw_cat_neg(input clk, input [7:0] a, b, input [40:0] k, output [80:0] q);
  assign q = {k, -32'(a < b), 8'h5};
endmodule
//@ iw_cat_diff - clk=2
module iw_cat_diff(input clk, input [7:0] a, b, c, input [40:0] k, output [80:0] q);
  assign q = {k, 32'(a < b) - 32'(b < c), a};
endmodule
//@ iw_cat_reg - clk=2
module iw_cat_reg(input clk, input [7:0] a, b, c, input [40:0] k, output logic [80:0] q);
  always_ff @(posedge clk) q <= {k, 32'(a < b) - 32'(b < c), a};
endmodule
//@ iw_cat_wire - clk=2
module iw_cat_wire(input clk, input [7:0] a, b, c, input [40:0] k, output [80:0] q);
  wire [31:0] diff = 32'(a < b) - 32'(b < c); assign q = {k, diff, a};
endmodule
//@ iw_quad - clk=2
module iw_quad(input clk, input we, input [1:0] a, input [7:0] d, input [15:0] k, output [51:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {k, 32'(m[0]) - 32'(m[1]), 4'h5};
endmodule
//@ iw_part - clk=2
module iw_part(input clk, input we, input [1:0] a, input [7:0] d, input [95:0] k, output logic [95:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= k; q[40 +: 32] <= 32'(m[0]) - 32'(m[1]); end
endmodule
//@ iw_part_comb - clk=2
module iw_part_comb(input clk, input we, input [1:0] a, input [7:0] d, input [95:0] k, output logic [95:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin q = k; q[40 +: 32] = 32'(m[0]) - 32'(m[1]); end
endmodule
//@ iw_part_var - clk=2
module iw_part_var(input clk, input we, input [1:0] a, input [7:0] d, input [5:0] s, input [95:0] k, output logic [95:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin q = k; q[s +: 32] = 32'(m[0]) - 32'(m[1]); end
endmodule
//@ iw_part_quad - clk=2
module iw_part_quad(input clk, input we, input [1:0] a, input [7:0] d, input [63:0] k, output logic [63:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[a] <= d; q <= k; q[10 +: 32] <= 32'(m[0]) - 32'(m[1]); end
endmodule
//@ iw_shl - clk=2
module iw_shl(input clk, input we, input [1:0] a, input [7:0] d, input [95:0] k, output [95:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = k | (96'(32'(m[0]) - 32'(m[1])) << 9);
endmodule
//@ iw_rep - clk=2
module iw_rep(input clk, input we, input [1:0] a, input [7:0] d, output [104:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {{3{32'(m[0]) - 32'(m[1])}}, 9'h1};
endmodule
//@ iw_struct - clk=2
module iw_struct(input clk, input we, input [1:0] a, input [7:0] d, input [47:0] k, output logic [95:0] q);
  typedef struct packed {logic [47:0] tag; logic [31:0] len; logic [15:0] id;} p_t; p_t p;
  logic [7:0] m [0:3]; always_ff @(posedge clk) begin if (we) m[a] <= d; p.tag <= k; p.len <= 32'(m[0]) - 32'(m[1]); p.id <= 16'h7; end
  assign q = p;
endmodule
//@ iw_struct_comb - clk=2
module iw_struct_comb(input clk, input we, input [1:0] a, input [7:0] d, input [47:0] k, output logic [95:0] q);
  typedef struct packed {logic [47:0] tag; logic [31:0] len; logic [15:0] id;} p_t; p_t p;
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin p.tag = k; p.len = 32'(m[0]) - 32'(m[1]); p.id = 16'h7; end
  assign q = p;
endmodule
//@ iw_sel_word - clk=2
module iw_sel_word(input clk, input we, input [1:0] a, input [7:0] d, input [63:0] k, output [31:0] q, output z);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  wire [95:0] w = {k[63:24], 32'(m[0]) - 32'(m[1]), k[23:0]}; assign q = w[79:48]; assign z = ^w;
endmodule
//@ iw_signed_shift - clk=2
module iw_signed_shift(input clk, input signed [31:0] a, input [40:0] k, output [80:0] q);
  assign q = {k, a >>> 3, 8'h5};
endmodule
//@ iw_signed_shift_var - clk=2
module iw_signed_shift_var(input clk, input signed [31:0] a, input [4:0] s, input [40:0] k, output [80:0] q);
  assign q = {k, a >>> s, 8'h5};
endmodule
//@ iw_sext - clk=2
module iw_sext(input clk, input signed [7:0] a, input [40:0] k, output [80:0] q);
  assign q = {k, 32'(a), 8'h5};
endmodule
//@ iw_sext_narrow - clk=2
module iw_sext_narrow(input clk, input signed [7:0] a, input [2:0] s, input [60:0] k, output [80:0] q, r);
  assign q = {k, a >>> s, 12'h5}; assign r = {k[40:0], 16'(a) >>> 2, 24'(a)};
endmodule
//@ iw_mux - clk=2
module iw_mux(input clk, input we, c, input [1:0] a, input [7:0] d, input [40:0] k, output [80:0] q);
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {k, c ? 32'(m[0]) - 32'(m[1]) : 32'(m[2]), 8'h5};
endmodule
//@ iw_elem16 - clk=2
module iw_elem16(input clk, input we, input [1:0] a, input [15:0] d, input [40:0] k, output [80:0] q);
  logic [15:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  assign q = {k, 32'(m[0]) + ~32'(m[1]), 8'h5};
endmodule
