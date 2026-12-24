//@ sn_iff_and_plain - clk=2
module sn_iff_and_plain(input clk, input e, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or posedge clk) q <= q + d; endmodule
//@ sn_iff_two - clk=2
module sn_iff_two(input clk, input e, f, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or posedge clk iff f) q <= q + d; endmodule
//@ sn_iff_edges - clk=2
module sn_iff_edges(input clk, input e, f, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or negedge clk iff f) q <= q + d; endmodule
//@ sn_iff_same - clk=2
module sn_iff_same(input clk, input e, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or negedge clk iff e) q <= q + d; endmodule
//@ sn_iff_wide - clk=2
module sn_iff_wide(input clk, input [3:0] e, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e) q <= q + d; endmodule
//@ sn_iff_reset rst_n clk=2
module sn_iff_reset(input clk, rst_n, input e, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk iff e or negedge rst_n) if (!rst_n) q <= 1; else q <= q + d; endmodule
//@ sn_iff_alias - clk=2
module sn_iff_alias(input clk, input e, f, input [7:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge clk iff e or posedge c2 iff f) q <= q + d; endmodule
//@ sn_iff_alias_plain - clk=2
module sn_iff_alias_plain(input clk, input e, input [7:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge c2 iff e or posedge clk) q <= q + d; endmodule
//@ sn_iff_alias_edges - clk=2
module sn_iff_alias_edges(input clk, input e, f, input [7:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge c2 iff e or negedge clk iff f) q <= q + d; endmodule
//@ sn_iff_inverted - clk=2
module sn_iff_inverted(input clk, input e, f, input [7:0] d, output logic [7:0] q); wire c2 = ~clk; always_ff @(posedge clk iff e or negedge c2 iff f) q <= q + d; endmodule
//@ sn_iff_port - clk=2
module snp(input c1, c2, input e, input [7:0] d, output logic [7:0] q); always_ff @(posedge c1 iff e or posedge c2) q <= q + d; endmodule
module sn_iff_port(input clk, input e, input [7:0] d, output [7:0] q); snp u(clk, clk, e, d, q); endmodule
//@ sn_alias_both - clk=2
module sn_alias_both(input clk, input [7:0] d, output logic [7:0] q); wire c2 = clk; always_ff @(posedge clk or negedge c2) q <= q + d; endmodule
//@ sn_partial_array - clk=2
module sn_partial_array(input clk, input [7:0] a, b, output logic [7:0] y, z);
  logic [7:0] x [0:1]; always @* begin x[0] = a; y = x[0] + x[1]; end always @* x[1] = b + 1; assign z = x[1];
endmodule
//@ sn_partial_bits - clk=2
module sn_partial_bits(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [15:0] x; always @* begin x[7:0] = a; y = x[7:0] + x[15:8]; end always @* x[15:8] = b ^ 3;
endmodule
//@ sn_partial_comb - clk=2
module sn_partial_comb(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:1]; always_comb begin x[0] = a; y = x[0] + x[1]; end always_comb x[1] = b + 1;
endmodule
//@ sn_partial_reg - clk=2
module sn_partial_reg(input clk, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:3]; logic [7:0] r; always_ff @(posedge clk) r <= b; always @* begin x[0] = a; x[2] = x[1] + 1; y = x[0] ^ x[2] ^ x[3]; end always @* begin x[1] = r + a; x[3] = r - 1; end
endmodule
//@ sn_partial_chain - clk=2
module sn_partial_chain(input clk, input [7:0] a, output logic [7:0] y);
  logic [7:0] x [0:4]; always @* begin x[0] = a; x[2] = x[1] + 1; x[4] = x[3] + 1; end always @* begin x[1] = x[0] ^ 5; x[3] = x[2] ^ 9; end assign y = x[4];
endmodule
//@ sn_partial_cond - clk=2
module sn_partial_cond(input clk, input c, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:1]; logic [7:0] r; always_ff @(posedge clk) r <= r + b; always @* begin if (c) x[0] = a; else x[0] = 3; y = x[1] - x[0]; end always @* begin x[1] = c ? r : b; end
endmodule
//@ sn_partial_gen - clk=2
module sn_partial_gen(input clk, input [7:0] a, b, output [7:0] y);
  logic [7:0] x [0:4]; assign x[0] = a; for (genvar i = 0; i < 4; i++) begin : g always @* begin x[i + 1] = x[i] + (b[i] ? 8'd3 : 8'd7); end end assign y = x[4];
endmodule
//@ sn_partial_idx - clk=2
module sn_partial_idx(input clk, input [1:0] i, input [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:3], z; always @* begin x[0] = a; x[1] = a + 1; y = x[i] + z; end always @* begin x[2] = b; x[3] = z; end always @* z = b ^ a;
endmodule
//@ sn_feedback - clk=2
module sn_feedback(input clk, input [7:0] a, input c, output logic [7:0] y, z);
  wire [7:0] w = y; always_comb begin y = a + 1; z = c ? w : a; end
endmodule
//@ sn_feedback_alias - clk=2
module fb(input [7:0] a, i, output logic [7:0] y, z); always_comb begin z = i ^ 1; y = a + 1; end endmodule
module sn_feedback_alias(input clk, input [7:0] a, output [7:0] y, z); fb u(a, y, y, z); endmodule
//@ sn_feedback_latch - clk=2
module sn_feedback_latch(input clk, input [7:0] a, input c, output logic [7:0] y, z);
  wire [7:0] w = y; always_latch begin if (c) z = w; y = a + 1; end
endmodule
//@ sn_star_task - clk=2
module sn_star_task(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] g; always_ff @(posedge clk) g <= g + b; function [7:0] f(input [7:0] x); f = x ^ g; endfunction always @* y = f(a); endmodule
//@ sn_star_mem - clk=2
module sn_star_mem(input clk, input [1:0] i, input [7:0] a, output logic [7:0] y); logic [7:0] m [0:3]; always_ff @(posedge clk) m[i] <= a; always @* y = m[~i] + m[0]; endmodule
//@ sn_list_partial - clk=2
module sn_list_partial(input clk, input [7:0] a, b, output logic [7:0] y); logic [7:0] x [0:1]; always @(a or b or x[1]) begin x[0] = a; y = x[0] + x[1]; end always @* x[1] = b + 1; endmodule
//@ sn_edge_of_bit - clk=2
module sn_edge_of_bit(input clk, input [7:0] d, output logic [7:0] q, output logic [3:0] n); always_ff @(posedge clk) n <= n + 1; always_ff @(posedge n[1]) q <= q + d; endmodule
//@ sn_edge_of_expr - clk=2
module sn_edge_of_expr(input clk, input e, input [7:0] d, output logic [7:0] q); logic h; always_ff @(negedge clk) h <= e; always_ff @(posedge (clk & h)) q <= q + d; endmodule
//@ sn_edge_same_twice - clk=2
module sn_edge_same_twice(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk or posedge clk) q <= q + d; endmodule
//@ sn_two_blocks_chain - clk=2
module sn_two_blocks_chain(input logic clk, input logic [7:0] a, output logic [15:0] y);
  logic [15:0] x [0:199];
  always_comb begin x[0] = 16'(a); for (int i = 1; i < 100; i++) x[2 * i] = x[2 * i - 1] + 1; end
  always_comb for (int i = 0; i < 100; i++) x[2 * i + 1] = x[2 * i] + 1;
  assign y = x[199];
endmodule
//@ sn_two_blocks_call - clk=2
module sn_two_blocks_call(input logic clk, input logic [7:0] a, input logic s, output logic [7:0] y);
  logic [7:0] x [0:3];
  function automatic [7:0] inc(input [7:0] v); /*verilator no_inline_task*/ return v + 1; endfunction
  always_comb begin x[0] = a; x[2] = inc(x[1]); end
  always_comb begin x[1] = inc(x[0]); x[3] = inc(x[2]); end
  assign y = x[3];
endmodule
//@ sn_two_blocks_index - clk=2
module sn_two_blocks_index(input logic clk, input logic [7:0] a, input logic s, output logic [7:0] y);
  logic [7:0] x [0:7];
  always_comb begin x[0] = a; x[1] = a; x[4] = 0; x[5] = 0; x[{2'b10, s}] = x[2] + 1; end
  always_comb begin x[2] = 0; x[3] = 0; x[2] = x[s] + 1; x[6] = x[4] + x[5] + 1; end
  assign y = x[6];
endmodule
//@ sn_two_blocks_case - clk=2
module sn_two_blocks_case(input logic clk, input logic [7:0] a, input logic s, output logic [7:0] y);
  logic [3:0][7:0] x;
  always_comb begin x[0] = a; case (x[1]) 1: x[2] = 5; 2, 3: x[2] = 9; default: x[2] = x[1] + 1; endcase end
  always_comb begin x[1] = x[0] + 1; unique if (x[2] == 9) x[3] = 7; else x[3] = x[2] + 1; end
  assign y = x[3];
endmodule
//@ sn_two_blocks_mem - clk=2
module sn_two_blocks_mem(input logic clk, input logic [7:0] a, input logic s, output logic [7:0] y);
  logic [7:0] x [0:3]; logic [7:0] m [0:3];
  always_ff @(posedge clk) m[a[1:0]] <= a;
  always_comb begin x[0] = m[a[3:2]]; x[2] = m[x[1][1:0]] + 1; end
  always_comb begin x[1] = x[0] + 1; x[3] = m[x[2][1:0]] + x[2]; end
  assign y = x[3];
endmodule
//@ sn_two_blocks_unpacked - clk=2
module sn_two_blocks_unpacked(input logic clk, input logic [7:0] a, b, output logic [7:0] y);
  logic [7:0] x [0:1]; logic [7:0] m [0:99];
  always_comb begin x[0] = a; for (int i = 0; i < 100; i++) m[i] = x[1] + i; end
  always_comb x[1] = b;
  assign y = m[7];
endmodule
//@ sn_two_blocks_sum - clk=2
module sn_two_blocks_sum(input logic clk, input logic [7:0] a, b, output logic [7:0] y, output logic [1:0][7:0] x);
  logic [7:0] n;
  always_comb begin x[0] = a; n = 0; for (int i = 0; i < 100; i++) n = n + (x[1] ^ i); end
  always_comb x[1] = b + 1;
  assign y = n;
endmodule
//@ sn_two_blocks_bits - clk=2
module sn_two_blocks_bits(input logic clk, input logic [7:0] b, input logic [99:0] a, output logic [7:0] y);
  logic [107:0] x;
  always_comb begin for (int i = 0; i < 100; i++) x[i] = a[99 - i]; y = x[107:100]; end
  always_comb x[107:100] = b;
endmodule
//@ sn_two_blocks_reg - clk=2
module sn_two_blocks_reg(input logic clk, input logic [7:0] b, input logic [99:0] a, output logic [7:0] y);
  logic [107:0] x; logic [7:0] r;
  always_ff @(posedge clk) r <= b;
  always_comb begin for (int i = 0; i < 100; i++) x[i] = a[99 - i]; y = x[107:100]; end
  always_comb x[107:100] = r + 1;
endmodule
//@ sn_two_blocks_star - clk=2
module sn_two_blocks_star(input logic clk, input logic [7:0] b, input logic [99:0] a, output logic [7:0] y);
  logic [107:0] x;
  always @* begin for (int i = 0; i < 100; i++) x[i] = a[99 - i]; y = x[107:100]; end
  always @* x[107:100] = b;
endmodule
