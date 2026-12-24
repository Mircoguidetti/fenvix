//@ ll_last_wins - clk=2
module ll_last_wins(input clk, input [99:0] x, output logic [15:0] q);
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) if (x[i]) q <= q + 16'(i);
endmodule
//@ ll_two_regs - clk=2
module ll_two_regs(input clk, input [99:0] x, output logic [15:0] q, r);
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) begin if (x[i]) q <= r + 16'(i); if (!x[i]) r <= q ^ 16'(i); end
endmodule
//@ ll_read_after - clk=2
module ll_read_after(input clk, input [99:0] x, output logic [15:0] q, output logic [15:0] t);
  always_ff @(posedge clk) begin automatic logic [15:0] s = 0; for (int i = 0; i < 100; i++) begin s = s + q; q <= s ^ 16'(x[i]); end t <= s; end
endmodule
//@ ll_shift_bits - clk=2
module ll_shift_bits(input clk, input d, output logic [99:0] q);
  always_ff @(posedge clk) begin for (int i = 1; i < 100; i++) q[i] <= q[i - 1]; q[0] <= d; end
endmodule
//@ ll_shift_mem - clk=2
module ll_shift_mem(input clk, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:99];
  always_ff @(posedge clk) begin for (int i = 1; i < 100; i++) m[i] <= m[i - 1]; m[0] <= d; end assign q = m[99] ^ m[50];
endmodule
//@ ll_blocking_mem - clk=2
module ll_blocking_mem(input clk, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:99];
  always_ff @(posedge clk) begin for (int i = 99; i > 0; i--) m[i] = m[i - 1]; m[0] = d; q <= m[99] + m[7]; end
endmodule
//@ ll_clear_then_set - clk=2
module ll_clear_then_set(input clk, input c, input [6:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:127];
  always_ff @(posedge clk) begin if (c) for (int i = 0; i < 128; i++) m[i] <= 8'(i); m[a] <= d; q <= m[~a]; end
endmodule
//@ ll_set_then_clear - clk=2
module ll_set_then_clear(input clk, input c, input [6:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:127];
  always_ff @(posedge clk) begin m[a] <= d; if (c) for (int i = 0; i < 128; i++) m[i] <= m[i] + 1; q <= m[a]; end
endmodule
//@ ll_partial_elem - clk=2
module ll_partial_elem(input clk, input [99:0] x, input [7:0] d, input [6:0] a, output logic [7:0] q);
  logic [7:0] m [0:99];
  always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin if (x[i]) m[i][3:0] <= d[3:0]; else m[i][7:5] <= d[7:5] ^ m[99 - i][2:0]; end q <= a < 100 ? m[a] : 0; end
endmodule
//@ ll_priority - clk=2
module ll_priority(input clk, input [99:0] x, output logic [6:0] q, output logic v);
  always_ff @(posedge clk) begin v <= 0; for (int i = 99; i >= 0; i--) if (x[i]) begin q <= 7'(i); v <= 1; end end
endmodule
//@ ll_break - clk=2
module ll_break(input clk, input [99:0] x, output logic [6:0] q, output logic [7:0] n);
  always_ff @(posedge clk) begin n <= n + 1; for (int i = 0; i < 100; i++) begin if (x[i] && i > n[5:0]) begin q <= 7'(i); n <= n + 2; break; end end end
endmodule
//@ ll_comb_count - clk=2
module ll_comb_count(input clk, input [199:0] x, output logic [7:0] n, output logic [15:0] s);
  always_comb begin n = 0; s = 0; for (int i = 0; i < 200; i++) begin n = n + x[i]; if (x[i]) s = {s[14:0], s[15] ^ i[0]}; end end
endmodule
//@ ll_crc - clk=2
module ll_crc(input clk, input [127:0] d, output logic [31:0] c);
  always_ff @(posedge clk) begin automatic logic [31:0] t = c; for (int i = 127; i >= 0; i--) t = {t[30:0], 1'b0} ^ ((t[31] ^ d[i]) ? 32'h04c1_1db7 : 32'h0); c <= t; end
endmodule
//@ ll_nested - clk=2
module ll_nested(input clk, input [255:0] x, output logic [15:0] q, r);
  always_ff @(posedge clk) for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) begin if (x[i * 16 + j]) q[i] <= q[j]; r <= r + q; end
endmodule
//@ ll_swap - clk=2
module ll_swap(input clk, input [99:0] x, output logic [7:0] a, b);
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) if (x[i]) begin a <= b + 1; b <= a - 8'(i); end
endmodule
//@ ll_task - clk=2
module ll_task(input clk, input [99:0] x, output logic [7:0] a, b);
  task step(input int i); if (x[i]) a <= b ^ 8'(i); b <= b + a; endtask
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) step(i);
endmodule
//@ ll_reset rst_n clk=2
module ll_reset(input clk, rst_n, input [6:0] a, input [7:0] d, output logic [7:0] q);
  logic [7:0] m [0:127];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < 128; i++) m[i] <= 8'(i ^ 5); q <= 0; end else begin m[a] <= d + q; q <= m[a ^ 7'h11]; end
endmodule
//@ ll_two_clocks - clk=2,clk2=6@1
module ll_two_clocks(input clk, clk2, input [99:0] x, output logic [7:0] a, b);
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) if (x[i]) a <= b + 8'(i);
  always_ff @(posedge clk2) for (int i = 0; i < 100; i++) if (!x[i]) b <= a ^ b ^ 8'(i);
endmodule
//@ ll_struct_mem - clk=2
module ll_struct_mem(input clk, input [99:0] x, input [6:0] a, output logic [8:0] q);
  typedef struct packed {logic v; logic [7:0] d;} e_t; e_t m [0:99];
  always_ff @(posedge clk) begin for (int i = 0; i < 100; i++) begin m[i].v <= x[i]; if (m[i].v) m[i].d <= m[i].d + 8'(i); end q <= a < 100 ? m[a] : 0; end
endmodule
