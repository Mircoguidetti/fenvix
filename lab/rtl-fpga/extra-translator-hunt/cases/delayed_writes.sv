//@ dw_queue_whole - clk=2
module dw_queue_whole(input clk, input [79:0] x, input [7:0] d, input [6:0] a, output logic [7:0] q); logic [7:0] m[80]; always_ff @(posedge clk) begin for (int i = 0; i < 80; i++) if (x[i]) m[i] <= d + i; m[a % 80] <= d ^ m[0]; q <= m[(a + 3) % 80]; end endmodule
//@ dw_queue_order - clk=2
module dw_queue_order(input clk, input [79:0] x, input [7:0] d, input [6:0] a, output logic [7:0] q); logic [7:0] m[80]; always_ff @(posedge clk) begin m[a % 80] <= 8'hee; for (int i = 0; i < 80; i++) if (x[i]) m[(a + i % 5) % 80] <= d + i; if (d[0]) m[a % 80] <= 8'h11; q <= m[a % 80]; end endmodule
//@ dw_queue_partial - clk=2
module dw_queue_partial(input clk, input [79:0] x, input [7:0] d, input [2:0] a, output logic [15:0] q); logic [15:0] m[8]; always_ff @(posedge clk) begin for (int i = 0; i < 80; i++) if (x[i]) m[i % 8][i / 8 +: 4] <= d[3:0] ^ i; m[a][15:12] <= d[7:4]; q <= m[a + 1]; end endmodule
//@ dw_queue_partial_mix - clk=2
module dw_queue_partial_mix(input clk, input [79:0] x, input [7:0] d, input [2:0] a, output logic [15:0] q); logic [15:0] m[8]; always_ff @(posedge clk) begin for (int i = 0; i < 80; i++) begin if (x[i]) m[i % 8][i / 8 +: 4] <= d[3:0] ^ i; if (i == 70 && d[0]) m[a] <= {2{d}}; if (i == 75 && x[i]) m[a][7] <= m[a + 1][3]; end q <= m[a + 1]; end endmodule
//@ dw_queue_wide - clk=2
module dw_queue_wide(input clk, input [79:0] x, input [7:0] d, input [1:0] a, output logic [99:0] q); logic [99:0] m[4]; always_ff @(posedge clk) begin for (int i = 0; i < 80; i++) if (x[i]) m[i % 4][i +: 11] <= {d, 3'b101} ^ i; m[a][99:60] <= m[a ^ 1][39:0]; q <= m[a ^ 2]; end endmodule
//@ dw_queue_2d - clk=2
module dw_queue_2d(input clk, input [71:0] x, input [7:0] d, input [2:0] a, b, output logic [7:0] q); logic [7:0] m[9][8]; always_ff @(posedge clk) begin for (int i = 0; i < 72; i++) if (x[i]) m[i / 8][i % 8] <= d ^ i; m[a][b] <= m[b][a] + 1; q <= m[8][a] ^ m[a][b]; end endmodule
//@ dw_queue_nested - clk=2
module dw_queue_nested(input clk, input [79:0] x, input [7:0] d, input [2:0] a, output logic [7:0] q); logic [7:0] m[8]; always_ff @(posedge clk) begin for (int i = 0; i < 80; i++) for (int j = 0; j < 80; j += 40) if (x[(i + j) % 80]) m[i % 8] <= m[j % 8] + d + i; q <= m[a]; end endmodule
//@ dw_two_clocks_mem - clk=2,ck2=6@1
module dw_two_clocks_mem(input clk, ck2, input we, wf, input [7:0] d, e, input [2:0] a, b, output logic [7:0] q); logic [7:0] m[8]; always @(posedge clk) begin if (we) m[a] <= d; q <= m[b]; end always @(posedge ck2) if (wf) m[{1'b1, b[1:0]}] <= e; endmodule
//@ dw_two_clocks_vec - clk=2,ck2=6@1
module dw_two_clocks_vec(input clk, ck2, input we, input [7:0] d, e, output logic [15:0] q); always @(posedge clk) if (we) q[7:0] <= d + q[15:8]; always @(posedge ck2) q[15:8] <= e ^ q[7:0]; endmodule
//@ dw_two_blocks_elements - clk=2
module dw_two_blocks_elements(input clk, input [7:0] d, e, input a, output logic [7:0] q); logic [7:0] m[4]; always_ff @(posedge clk) begin m[0] <= d; m[1] <= m[2] + 1; end always_ff @(posedge clk) begin m[2] <= m[0] ^ e; m[3] <= m[1]; end assign q = a ? m[3] : m[2]; endmodule
//@ dw_same_twice - clk=2
module dw_same_twice(input clk, input [7:0] d, input [2:0] a, b, input we, output logic [7:0] q); logic [7:0] m[8]; always_ff @(posedge clk) begin m[a] <= d; m[b] <= ~d; if (we) m[a][3:0] <= 4'h7; m[b][7] <= we; q <= m[a] ^ m[b]; end endmodule
//@ dw_same_twice_vec - clk=2
module dw_same_twice_vec(input clk, input [7:0] d, input [2:0] a, b, input we, output logic [71:0] q); always_ff @(posedge clk) begin q[a * 8 +: 8] <= d; q[b * 8 +: 16] <= {~d, d}; if (we) q[a * 4 +: 4] <= 4'h7; q[b] <= we; q[71] <= q[a]; end endmodule
//@ dw_index_changes - clk=2
module dw_index_changes(input clk, input [7:0] d, input we, output logic [7:0] q); logic [2:0] i; logic [7:0] m[8]; always_ff @(posedge clk) begin i <= i + 1; m[i] <= d; if (we) m[i + 1] <= d + 1; q <= m[i + 2]; end endmodule
//@ dw_index_blocking - clk=2
module dw_index_blocking(input clk, input [7:0] d, input we, output logic [7:0] q); logic [2:0] i; logic [7:0] m[8]; always @(posedge clk) begin i = d[2:0]; m[i] <= d; i = i + 1; m[i] <= d + 1; i = i + 3; if (we) m[i] <= d + 2; q <= m[i]; end endmodule
//@ dw_value_blocking - clk=2
module dw_value_blocking(input clk, input [79:0] d, input we, output logic [79:0] q, r); logic [79:0] t; always @(posedge clk) begin t = d + 1; q <= t; t = t ^ q; if (we) r <= t; t = '0; end endmodule
//@ dw_struct - clk=2
module dw_struct(input clk, input [7:0] d, input [1:0] a, b, input we, output logic [11:0] q); typedef struct packed {logic [3:0] h; logic [7:0] l;} t; t m[4]; always_ff @(posedge clk) begin m[a].l <= d; if (we) m[b].h <= d[3:0]; if (d[0]) m[b] <= '{h: m[a].l[3:0], l: m[a].h}; q <= m[a]; end endmodule
//@ dw_swap - clk=2
module dw_swap(input clk, input [7:0] d, input [1:0] a, b, input we, output logic [7:0] q); logic [7:0] m[4]; always_ff @(posedge clk) begin if (we) m[a] <= d; else begin m[a] <= m[b]; m[b] <= m[a]; end q <= m[0] + m[3]; end endmodule
//@ dw_concat - clk=2
module dw_concat(input clk, input [7:0] d, input [1:0] a, b, input we, output logic [7:0] q, r); logic [7:0] m[4]; always_ff @(posedge clk) begin {m[a], m[b][3:0], q[0]} <= {d, d[4:0]}; {q[7:4], q[3:1]} <= m[b][6:0]; {r[3:0], r[7:4]} <= {r[6:0], we}; end endmodule
//@ dw_reset_loop rst_n clk=2
module dw_reset_loop(input clk, rst_n, input [7:0] d, input [6:0] a, output logic [7:0] q); logic [7:0] m[100]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < 100; i++) m[i] <= i; q <= 0; end else begin m[a % 100] <= d; q <= m[(a + 1) % 100]; end endmodule
//@ dw_shift_loop - clk=2
module dw_shift_loop(input clk, input [7:0] d, input e, input [6:0] a, output logic [7:0] q); logic [7:0] m[100]; always_ff @(posedge clk) if (e) begin m[0] <= d; for (int i = 1; i < 100; i++) m[i] <= m[i - 1]; q <= m[a % 100]; end endmodule
//@ dw_sort_loop - clk=2
module dw_sort_loop(input clk, input [7:0] d, input e, output logic [7:0] q, r); logic [7:0] m[70]; always_ff @(posedge clk) begin if (e) m[0] <= d; for (int i = 1; i < 70; i++) if (m[i - 1] > m[i]) begin m[i] <= m[i - 1]; m[i - 1] <= m[i]; end q <= m[69]; r <= m[1]; end endmodule
//@ dw_scalar_loop - clk=2
module dw_scalar_loop(input clk, input [79:0] x, input [7:0] d, output logic [6:0] n, output logic f, output logic [79:0] y); always_ff @(posedge clk) begin f <= 0; for (int i = 0; i < 80; i++) begin if (x[i]) begin n <= i; f <= 1; end y[79 - i] <= x[i] ^ d[i % 8]; end end endmodule
//@ dw_bits_loop - clk=2
module dw_bits_loop(input clk, input [79:0] x, input [3:0] k, output logic [79:0] y); always_ff @(posedge clk) for (int i = 0; i < 80; i++) if (x[i]) y[(i + k) % 80] <= ~x[(i + 1) % 80]; endmodule
//@ dw_function_loop - clk=2
module dw_function_loop(input clk, input [79:0] x, input [7:0] d, output logic [7:0] q); logic [7:0] m[80]; task automatic w(input int i, input [7:0] v); if (x[i]) m[i] <= v; endtask always_ff @(posedge clk) begin for (int i = 0; i < 80; i++) w(i, d ^ i); q <= m[d % 80]; end endmodule
//@ dw_mem_and_latch - clk=2
module dw_mem_and_latch(input clk, input [7:0] d, input [1:0] a, input e, output logic [7:0] q); logic [7:0] m[4]; logic [7:0] l; always_latch if (e) l = m[a] ^ d; always_ff @(posedge clk) begin m[a] <= l; q <= l + m[~a]; end endmodule
//@ dw_enable_chain - clk=2
module dw_enable_chain(input clk, input [7:0] d, input [3:0] e, output logic [7:0] q[4]); always_ff @(posedge clk) begin if (e[0]) q[0] <= d; if (e[1]) q[1] <= q[0]; if (e[0]) q[2] <= q[1]; if (e[1] & e[0]) q[3] <= q[2]; if (e[0]) q[1][0] <= 1; end endmodule
