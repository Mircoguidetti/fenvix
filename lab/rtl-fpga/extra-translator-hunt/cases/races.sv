//@ ra_clock_as_data - clk=2
module ra_clock_as_data(input clk, input [7:0] a, b, output logic [7:0] q, r); wire [7:0] w = clk ? a : b; always_ff @(posedge clk) q <= w; always_ff @(negedge clk) r <= w; endmodule
//@ ra_clock_as_data_gate - clk=2
module ra_clock_as_data_gate(input clk, input e, input [7:0] a, output logic [7:0] q); wire g = clk & e; wire [7:0] w = g ? a : ~a; always_ff @(posedge g) q <= w; endmodule
//@ ra_clock_direct - clk=2
module ra_clock_direct(input clk, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) q <= a + clk; endmodule
//@ ra_clock_inverted - clk=2
module ra_clock_inverted(input clk, input [7:0] a, output logic [7:0] q, r); wire n = ~clk; always_ff @(posedge clk) q <= a + n; always_ff @(posedge n) r <= a + clk; endmodule
//@ ra_clock_latch - clk=2
module ra_clock_latch(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] l; always_latch if (!clk) l = a; always_ff @(posedge clk) q <= l; endmodule
//@ ra_clock_latch_high - clk=2
module ra_clock_latch_high(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] l; always_latch if (clk) l = a; always_ff @(posedge clk) q <= l; endmodule
//@ ra_reset_as_data rst_n clk=2
module ra_reset_as_data(input clk, rst_n, input [7:0] a, output logic [7:0] q); wire [7:0] w = rst_n ? a : 8'h55; always_ff @(posedge clk or negedge rst_n) q <= w; endmodule
//@ ra_reset_value_wire rst_n clk=2
module ra_reset_value_wire(input clk, rst_n, input [7:0] a, output logic [7:0] q); wire [7:0] w = a ^ {8{rst_n}}; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= w; else q <= q + 1; endmodule
//@ ra_derived_blocking - clk=2
module ra_derived_blocking(input clk, input [7:0] a, output logic [7:0] q, r); logic c; always @(posedge clk) begin c = ~c; q <= a; end always @(posedge c) r <= q; endmodule
//@ ra_derived_nonblocking - clk=2
module ra_derived_nonblocking(input clk, input [7:0] a, output logic [7:0] q, r); logic c; always @(posedge clk) begin c <= ~c; q <= a; end always @(posedge c) r <= q; endmodule
//@ ra_derived_wire - clk=2
module ra_derived_wire(input clk, input [7:0] a, output logic [7:0] q, r); logic [1:0] n; wire c = n[1]; wire [7:0] w = q + n; always @(posedge clk) begin n <= n + 1; q <= a; end always @(posedge c) r <= w; endmodule
//@ ra_enable_glitch - clk=2
module ra_enable_glitch(input clk, input [7:0] a, output logic [7:0] q, r); logic e; wire g = clk & e; always_ff @(posedge clk) begin e <= a[0]; q <= a; end always_ff @(posedge g) r <= q; endmodule
//@ ra_two_edges - clk=2
module ra_two_edges(input clk, input [7:0] a, output logic [7:0] q); always @(posedge clk, negedge clk) q <= q + (clk ? a : 8'd1); endmodule
//@ ra_blocking_then_edge - clk=2
module ra_blocking_then_edge(input clk, input [7:0] a, output logic [7:0] q, r); logic p; always @(posedge clk) begin p = 0; p = a[0]; q = a; end always @(posedge p) r <= q + 1; endmodule
//@ ra_blocking_pulse - clk=2
module ra_blocking_pulse(input clk, input [7:0] a, output logic [7:0] r); logic p; always @(posedge clk) begin p = 1; p = a[0]; p = 0; end always @(posedge p) r <= r + 1; endmodule
//@ ra_toggle_event - clk=2
module ra_toggle_event(input clk, input [7:0] a, output logic [7:0] q, r); logic t; always @(posedge clk) if (a[0]) t <= ~t; always @(t) r = r + 1; always @(posedge t or negedge t) q <= q + 1; endmodule
//@ ra_wire_own_blocking_port - clk=2
module rw(input clk, input [7:0] a, w, output logic [7:0] x, q); always @(posedge clk) begin x = a; q <= w; end endmodule
module ra_wire_own_blocking_port(input clk, input [7:0] a, output [7:0] q); wire [7:0] x; rw u(clk, a, x ^ 8'h0f, x, q); endmodule
//@ ra_same_block_other_var - clk=2
module ra_same_block_other_var(input clk, input [7:0] a, output logic [7:0] q, x, y); always @(posedge clk) begin x = a; y = x + 1; q <= y; end endmodule
//@ ra_task_blocking - clk=2
module ra_task_blocking(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire w = x[0]; task t; x = a; endtask always @(posedge clk) begin t; if (w) q <= a; else q <= ~a; end endmodule
//@ ra_blocking_index - clk=2
module ra_blocking_index(input clk, input [7:0] a, output logic [7:0] q); logic [1:0] i; logic [7:0] m[4]; wire [7:0] w = m[i]; always @(posedge clk) begin m[a[1:0]] <= a; i = i + 1; q <= w; end endmodule
//@ ra_blocking_enable - clk=2
module ra_blocking_enable(input clk, input [7:0] a, output logic [7:0] q); logic e; wire f = ~e; always @(posedge clk) begin e = a[0]; if (f) q <= a; end endmodule
//@ ra_blocking_enable_vector - clk=2
module ra_blocking_enable_vector(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] s; wire f = s[7:4] == s[3:0]; always @(posedge clk) begin s = {s[6:0], a[0]}; q <= {q[6:0], f}; end endmodule
//@ ra_latch_own_wire - clk=2
module ra_latch_own_wire(input clk, input e, input [7:0] a, output logic [7:0] x, y); wire [7:0] w = x + 1; always_latch if (e) begin x = a; y = w; end endmodule
//@ ra_other_block_wire - clk=2
module ra_other_block_wire(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w = x + 1; always @(posedge clk) x = a; always @(posedge clk) q <= w; endmodule
//@ ra_other_block_wire_clock2 - clk=2,ck2=2
module ra_other_block_wire_clock2(input clk, ck2, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w = x + 1; always @(posedge clk) x <= a; always @(posedge ck2) q <= w; endmodule
