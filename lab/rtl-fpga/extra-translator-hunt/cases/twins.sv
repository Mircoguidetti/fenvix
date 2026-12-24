//@ tw_init - clk=2
module tw_init(input clk, input en, input [7:0] d, output logic [7:0] p = 1, q = 2); always_ff @(posedge clk) if (en) p <= d; always_ff @(posedge clk) if (en) q <= d; endmodule
//@ tw_init_plain - clk=2
module tw_init_plain(input clk, input [7:0] d, output logic [7:0] p = 1, q = 2); always_ff @(posedge clk) p <= d; always_ff @(posedge clk) q <= d; endmodule
//@ tw_init_wire - clk=2
module tw_init_wire(input clk, input en, input [7:0] d, output [7:0] o, r); logic [7:0] p = 1, q = 2; wire [7:0] a = p + 1, b = q + 1; always_ff @(posedge clk) if (en) p <= d; always_ff @(posedge clk) if (en) q <= d; assign o = a; assign r = b; endmodule
//@ tw_init_feedback - clk=2
module tw_init_feedback(input clk, input [7:0] d, output logic [7:0] p = 1, q = 2); always_ff @(posedge clk) p <= p + d; always_ff @(posedge clk) q <= q + d; endmodule
//@ tw_latch - clk=2
module tw_latch(input clk, input en, input [7:0] d, output logic [7:0] p, q); initial begin p = 5; q = 9; end always_latch if (en) p = d; always_latch if (en) q = d; endmodule
//@ tw_latch_blocks - clk=2
module tw_latch_blocks(input clk, input en, f, input [7:0] d, output logic [7:0] p, q); wire g = en & f, h = en & f; always_latch if (g) p = d; always_latch if (h) q = d; endmodule
//@ tw_reset_value rst_n clk=2
module tw_reset_value(input clk, rst_n, input en, input [7:0] d, output logic [7:0] p, q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 1; else if (en) p <= d; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 2; else if (en) q <= d; endmodule
//@ tw_edges - clk=2
module tw_edges(input clk, input [7:0] d, output logic [7:0] p, q); always_ff @(posedge clk) p <= d; always_ff @(negedge clk) q <= d; endmodule
//@ tw_clock_gates - clk=2
module tw_clock_gates(input clk, input en, input [7:0] d, output logic [7:0] p, q); logic l, m; always_latch if (!clk) l = en; always_latch if (!clk) m = en; wire g = clk & l, h = clk & m; always_ff @(posedge g) p <= d; always_ff @(posedge h) q <= p; endmodule
//@ tw_instances - clk=2
module tc #(parameter I = 0)(input clk, en, input [7:0] d, output logic [7:0] q = I); always_ff @(posedge clk) if (en) q <= d; endmodule
module tw_instances(input clk, input en, input [7:0] d, output [7:0] p, q, r); tc #(3) u(clk, en, d, p); tc #(4) v(clk, en, d, q); tc #(4) w(clk, en, d, r); endmodule
//@ tw_memories - clk=2
module tw_memories(input clk, input we, input [1:0] a, b, input [7:0] d, output [7:0] p, q); logic [7:0] m[4] = '{1, 2, 3, 4}, n[4] = '{5, 6, 7, 8}; always_ff @(posedge clk) if (we) m[a] <= d; always_ff @(posedge clk) if (we) n[a] <= d; assign p = m[b]; assign q = n[b]; endmodule
//@ tw_blocking - clk=2
module tw_blocking(input clk, input en, input [7:0] d, output logic [7:0] o); logic [7:0] p = 1, q = 2; always @(posedge clk) if (en) p = d; always @(posedge clk) if (en) q = d; assign o = p - q; endmodule
//@ tw_expression - clk=2
module tw_expression(input clk, input [7:0] a, b, input s, output [8:0] o, output [7:0] p); wire signed [7:0] x = a + b; wire [7:0] y = a + b; assign o = $signed(x) + (s ? 9'(signed'(y)) : {1'b0, y}); assign p = x >>> 1 ^ y >>> 1; endmodule
//@ tw_same_name_scope - clk=2
module tw_same_name_scope(input clk, input en, input [7:0] d, output logic [7:0] o); if (1) begin : g logic [7:0] p = 1; always_ff @(posedge clk) if (en) p <= d; end if (1) begin : h logic [7:0] p = 2; always_ff @(posedge clk) if (en) p <= d; end assign o = g.p ^ h.p; endmodule
//@ tw_width - clk=2
module tw_width(input clk, input en, input [7:0] d, output logic [7:0] p = 0, output logic [9:0] q = 10'h300); always_ff @(posedge clk) if (en) p <= d; always_ff @(posedge clk) if (en) q <= d; endmodule
//@ tw_partial - clk=2
module tw_partial(input clk, input en, input [7:0] d, output logic [15:0] q = 16'h1234); always_ff @(posedge clk) if (en) q[7:0] <= d; always_ff @(posedge clk) if (en) q[15:8] <= d; endmodule
//@ tw_never - clk=2
module tw_never(input clk, input [7:0] d, output logic [7:0] p = 1, q = 2, r); wire z = d[0] & ~d[0]; always_ff @(posedge clk) if (z) p <= d; always_ff @(posedge clk) if (z) q <= d; always_ff @(posedge clk) r <= p + q; endmodule
