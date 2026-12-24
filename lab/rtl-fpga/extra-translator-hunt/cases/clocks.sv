//@ k_both_edges - clk=2
module k_both_edges(input clk, input [7:0] d, output logic [7:0] p, n, output [7:0] o); always_ff @(posedge clk) p <= d ^ n; always_ff @(negedge clk) n <= p + d; assign o = clk ? p : n; endmodule
//@ k_ddr - clk=2
module k_ddr(input clk, input [7:0] d, output logic [7:0] q); always @(posedge clk or negedge clk) q <= {q[6:0], ^d}; endmodule
//@ k_edge_kw - clk=2
module k_edge_kw(input clk, input [7:0] d, output logic [7:0] q, output logic [7:0] r); always @(edge clk) q <= q + d; always @(clk) r <= q ^ d; endmodule
//@ k_two - clk=2,clk2=6@1
module k_two(input clk, clk2, input [7:0] d, output logic [7:0] a, b, c); always_ff @(posedge clk) a <= d + c; always_ff @(posedge clk2) b <= a; always_ff @(negedge clk2) c <= b ^ a; endmodule
//@ k_two_same - clk=2,clk2=2
module k_two_same(input clk, clk2, input [7:0] d, output logic [7:0] a, b, c); always_ff @(posedge clk) a <= d + c; always_ff @(posedge clk2) b <= a; always_ff @(negedge clk2) c <= b ^ a; endmodule
//@ k_div - clk=2
module k_div(input clk, input [7:0] d, output logic q, output logic [7:0] r, s); always_ff @(posedge clk) q <= ~q; always_ff @(posedge q) r <= d + r; always_ff @(negedge q) s <= r; endmodule
//@ k_div_bit - clk=2
module k_div_bit(input clk, input [7:0] d, output logic [2:0] c, output logic [7:0] r, s); always_ff @(posedge clk) c <= c + 1; always_ff @(posedge c[2]) r <= d + r; always_ff @(negedge c[1]) s <= r ^ d; endmodule
//@ k_gate_and - clk=2
module k_gate_and(input clk, input en, input [7:0] d, output logic [7:0] r); logic l; always_latch if (!clk) l = en; wire g = clk & l; always_ff @(posedge g) r <= r + d; endmodule
//@ k_gate_mem - clk=2
module k_gate_mem(input clk, input en, input [1:0] a, b, input [7:0] d, output [7:0] o); logic l; always_latch if (!clk) l = en; wire g = clk & l; logic [7:0] m [0:3]; always_ff @(posedge g) m[a] <= d + m[b]; assign o = m[b]; endmodule
//@ k_gate_or - clk=2
module k_gate_or(input clk, input en, input [7:0] d, output logic [7:0] r); logic l; always_ff @(posedge clk) l <= en; wire g = clk | l; always_ff @(posedge g) r <= r + d; endmodule
//@ k_mux - clk=2,clk2=6@1
module k_mux(input clk, clk2, input s, input [7:0] d, output logic [7:0] r); logic sr; always_ff @(negedge clk) sr <= s; wire g = sr ? clk : clk2; always_ff @(posedge g) r <= r + d; endmodule
//@ k_inv - clk=2
module k_inv(input clk, input [7:0] d, output logic [7:0] r, s); wire n = ~clk; wire nn = ~n; always_ff @(posedge n) r <= d; always_ff @(posedge nn) s <= r; endmodule
//@ k_as_data - clk=2,clk2=4
module k_as_data(input clk, clk2, input [7:0] d, output logic [7:0] r, output logic x, output o); always_ff @(posedge clk) begin r <= clk2 ? d : r; x <= clk2 ^ clk; end assign o = clk2 & d[0]; endmodule
//@ k_mem_dual - clk=2,clk2=6@1
module k_mem_dual(input clk, clk2, input wa, wb, input [2:0] a, b, input [7:0] d, e, output logic [7:0] qa, qb); logic [7:0] m [0:7]; always_ff @(posedge clk) begin if (wa) m[a] <= d; qa <= m[a]; end always_ff @(posedge clk2) begin if (wb) m[b] <= e; qb <= m[b]; end endmodule
//@ k_mem_neg - clk=2
module k_mem_neg(input clk, input w, input [2:0] a, b, input [7:0] d, output logic [7:0] q, output [7:0] o); logic [7:0] m [0:7]; always_ff @(posedge clk) if (w) m[a] <= d; always_ff @(negedge clk) q <= m[b]; assign o = m[a] ^ q; endmodule
//@ k_ripple - clk=2
module k_ripple(input clk, output logic [3:0] c, input d, output logic [3:0] e); always @(negedge clk) c[0] <= ~c[0]; always @(negedge c[0]) c[1] <= ~c[1]; always @(negedge c[1]) c[2] <= ~c[2] ^ d; always @(negedge c[2]) c[3] <= ~c[3]; always @(posedge clk) e <= c; endmodule
//@ k_pulse - clk=2
module k_pulse(input clk, input go, input [3:0] d, output logic t, output logic [3:0] n); always_ff @(posedge clk) t <= t ^ go; logic u; always_ff @(posedge clk) u <= t; wire p = t ^ u; always_ff @(posedge p) n <= n + d; endmodule
//@ k_toggle_cdc - clk=2,clk2=10@3
module k_toggle_cdc(input clk, clk2, input go, input [3:0] d, output logic [3:0] q); logic t; logic [3:0] h; logic [2:0] s; always_ff @(posedge clk) if (go) begin t <= ~t; h <= d; end always_ff @(posedge clk2) begin s <= {s[1:0], t}; if (s[2] ^ s[1]) q <= h; end endmodule
//@ k_three - clk=2,clk2=6@1,clk3=4
module k_three(input clk, clk2, clk3, input [7:0] d, output logic [7:0] a, b, c); always_ff @(posedge clk) a <= d ^ c; always_ff @(posedge clk2) b <= a + c; always_ff @(negedge clk3) c <= b + 1; endmodule
//@ k_neg_only - clk=2
module k_neg_only(input clk, input [7:0] d, output logic [7:0] a); always_ff @(negedge clk) a <= a + d; endmodule
//@ k_clk_out - clk=2
module k_clk_out(input clk, input en, output o, output g, output logic q); assign o = ~clk; assign g = clk & en; always_ff @(posedge clk) q <= en; endmodule
//@ k_vector_clk - ck=2
module k_vector_clk(input ck, input [3:0] d, output logic [3:0] q); wire [2:0] v = {d[0], 1'b0, ck}; always @(posedge v) q <= q + d; endmodule
//@ k_expr_event - clk=2
module k_expr_event(input clk, input [3:0] a, b, output logic [3:0] q); always @(posedge (clk ^ 1'b0)) q <= a; logic [3:0] r; always @(a or b) r = a & b; endmodule
//@ k_unused_input_clk - clk=2,clk2=4
module k_unused_input_clk(input clk, clk2, input [3:0] a, output logic [3:0] q, output [3:0] w); always_ff @(posedge clk) q <= a; assign w = {4{clk2}} & q; endmodule
//@ k_nba_chain_delta - clk=2
module k_nba_chain_delta(input clk, input d, output logic a, b, c, input [3:0] x, output logic [3:0] y); always_ff @(posedge clk) a <= d; always_ff @(posedge a) b <= ~b; always_ff @(posedge b) begin c <= ~c; y <= x; end endmodule
