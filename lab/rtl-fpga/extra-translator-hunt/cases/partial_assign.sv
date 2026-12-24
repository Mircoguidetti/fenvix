//@ nba_dyn_lanes - clk=2
module nba_dyn_lanes(input clk, input [2:0] i, j, input [7:0] d, e, output logic [63:0] q);
  always_ff @(posedge clk) begin q[8*i +: 8] <= d; q[8*j +: 4] <= e[3:0]; end
endmodule
//@ nba_overlap - clk=2
module nba_overlap(input clk, input [4:0] i, input [7:0] d, output logic [31:0] q);
  always_ff @(posedge clk) begin q <= {q[30:0], d[0]}; q[i -: 3] <= d[2:0]; q[3:0] <= d[7:4]; end
endmodule
//@ blocking_then_nba_bits - clk=2
module blocking_then_nba_bits(input clk, input [7:0] d, output logic [7:0] q, r);
  always_ff @(posedge clk) begin r = d; r[3] = r[0] ^ r[7]; q[3:0] <= r[4:1]; r[7:4] = r[3:0]; q[7:4] <= r[7:4]; end
endmodule
//@ mem_part_dyn - clk=2
module mem_part_dyn(input clk, input [1:0] a, b, input [2:0] p, input [7:0] d, output [31:0] o);
  logic [31:0] m [0:3];
  always_ff @(posedge clk) begin m[a][4*p +: 4] <= d[3:0]; m[b][p] <= d[7]; end
  assign o = m[b];
endmodule
//@ mem_part_loop - clk=2
module mem_part_loop(input clk, input [1:0] a, input [3:0] we, input [31:0] d, output logic [31:0] o);
  logic [31:0] m [0:3];
  always_ff @(posedge clk) begin for (int k = 0; k < 4; k++) if (we[k]) m[a][8*k +: 8] <= d[8*k +: 8]; o <= m[a]; end
endmodule
//@ mem_same_elem_twice - clk=2
module mem_same_elem_twice(input clk, input [1:0] a, b, input c, input [7:0] d, e, output logic [7:0] o);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) begin m[a] <= d; if (c) m[b] <= e; m[a][0] <= 1'b1; end
  assign o = m[b];
endmodule
//@ mem_blocking_rmw - clk=2
module mem_blocking_rmw(input clk, input [1:0] a, b, input [7:0] d, output logic [7:0] o);
  logic [7:0] m [0:3];
  always_ff @(posedge clk) begin m[a] = m[a] + d; m[b][3:0] = m[a][7:4]; o <= m[b]; end
endmodule
//@ concat_lhs - clk=2
module concat_lhs(input clk, input [7:0] a, b, output logic [3:0] x, output logic [7:0] y, output logic z, output logic [7:0] m0);
  logic [7:0] m [0:1];
  always_ff @(posedge clk) begin {z, x, y[6:3]} <= a + b; {m[a[0]], y[0]} <= {b, a[7]}; end
  assign m0 = m[0];
endmodule
//@ concat_swap - clk=2
module concat_swap(input clk, input ld, input [7:0] a, b, output logic [7:0] x, y);
  always_ff @(posedge clk) if (ld) {x, y} = {a, b}; else {x[3:0], y, x[7:4]} = {y, x};
endmodule
//@ stream_lhs - clk=2
module stream_lhs(input clk, input [23:0] a, output logic [7:0] x, y, z, output [23:0] r, s, t, output logic [11:0] u);
  always_comb {<<8{x, y, z}} = a;
  assign r = {<<5{a}}; assign s = {<<{a}}; assign t = {>>4{a}};
  always_comb {<<3{u}} = a[11:0];
endmodule
//@ stream_wide - clk=2
module stream_wide(input clk, input [99:0] a, output [99:0] r, s, output [66:0] t);
  assign r = {<<7{a}}; assign s = {<<32{a}}; assign t = {<<16{a[66:0]}};
endmodule
//@ latch_bits - clk=2
module latch_bits(input clk, input [2:0] i, input en, input [7:0] d, output logic [7:0] q);
  always_latch if (en) q[i] = d[i];
endmodule
//@ comb_default_bits - clk=2
module comb_default_bits(input clk, input [2:0] i, j, input [7:0] d, output logic [7:0] q, output logic [7:0] w);
  always_comb begin q = '0; q[i] = d[0]; q[j +: 2] = d[2:1]; w = q; w[7-i] = ~q[i]; end
endmodule
//@ split_assigns - clk=2
module split_assigns(input clk, input [7:0] a, output [15:0] y, output logic [15:0] z);
  assign y[3:0] = a[7:4]; assign y[15:12] = y[3:0] + 4'd1; assign y[11:4] = {y[15:12], y[3:0]};
  always_comb z[7:0] = z[15:8] ^ a; assign z[15:8] = a + 8'd3;
endmodule
//@ undriven_bits - clk=2
module undriven_bits(input clk, input [3:0] a, output [7:0] y, output logic [7:0] r);
  assign y[5:2] = a; always_ff @(posedge clk) r[6:3] <= a;
endmodule
//@ past_end_write - clk=2
module past_end_write(input clk, input [3:0] i, input [4:0] d, output logic [9:0] q);
  always_ff @(posedge clk) q[i +: 5] <= d;
endmodule
//@ neg_index_write - clk=2
module neg_index_write(input clk, input [2:0] i, input d, input [3:0] e, output logic [5:2] q, output logic [0:5] r, output logic [-1:4] s);
  always_ff @(posedge clk) begin if (i >= 2 && i <= 5) q[i] <= d; if (i < 5) r[i] <= d; if (i < 4) s[i] <= e[0]; r[1:3] <= e[2:0]; end
endmodule
//@ minus_colon - clk=2
module minus_colon(input clk, input [3:0] i, input [31:0] d, output [3:0] a, output logic [0:15] r, output [2:0] b);
  assign a = d[{1'b0, i} + 5'd3 -: 4];
  always_ff @(posedge clk) begin r <= d[15:0]; if (i < 13) r[i +: 3] <= d[18:16]; end
  assign b = i > 2 ? r[i -: 3] : 3'd0;
endmodule
//@ nested_sel - clk=2
module nested_sel(input clk, input [31:0] d, input [1:0] i, input [2:0] j, output [3:0] o, output logic [31:0] q);
  assign o = d[8*i +: 8][j[1:0] +: 4];
  always_ff @(posedge clk) q[8*i +: 8][j] <= d[0];
endmodule
//@ nba_in_loop_shift - clk=2
module nba_in_loop_shift(input clk, input d, output logic [7:0] q, output logic [7:0] b);
  always_ff @(posedge clk) begin for (int i = 7; i > 0; i--) q[i] <= q[i-1]; q[0] <= d; for (int i = 7; i > 0; i--) b[i] = b[i-1]; b[0] = d; end
endmodule
//@ nba_to_comb_mem - clk=2
module nba_to_comb_mem(input clk, input [7:0] d, input [1:0] a, output logic [7:0] y);
  logic [7:0] m [0:3];
  always_comb begin for (int i = 0; i < 4; i++) m[i] = d + 8'(i); m[a] = ~d; y = m[~a]; end
endmodule
//@ reset_partial rst_n clk=2
module reset_partial(input clk, rst_n, input [7:0] d, input [2:0] i, output logic [7:0] q, output logic [7:0] m1);
  logic [7:0] m [0:3];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q[3:0] <= '0; m[0] <= 8'h5; end else begin q <= {q[6:0], d[i]}; m[i[1:0]] <= d; end
  assign m1 = m[1] ^ m[0];
endmodule
