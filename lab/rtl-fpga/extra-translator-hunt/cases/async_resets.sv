//@ r_low rst_n clk=2
module r_low(input clk, rst_n, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 4'h9; else q <= q + d; endmodule
//@ r_nonconst rst_n clk=2
module r_nonconst(input clk, rst_n, input [3:0] d, i, output logic [3:0] q); always_ff @(posedge clk or negedge rst_n) if (~rst_n) q <= i; else q <= q ^ d; endmodule
//@ r_two r1,s1 clk=2
module r_two(input clk, r1, s1, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or posedge r1 or posedge s1) if (r1) q <= 0; else if (s1) q <= 4'hf; else q <= d; endmodule
//@ r_two_mixed r1,s1 clk=2
module r_two_mixed(input clk, r1, s1, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or negedge r1 or posedge s1) if (!r1) q[1:0] <= 0; else if (s1) q <= {q[1:0], 2'b11}; else q <= d + q; endmodule
//@ r_wrong_order rst clk=2
module r_wrong_order(input clk, rst, en, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk or posedge rst) if (en) q <= d; else if (rst) q <= 0; endmodule
//@ r_partial rst clk=2
module r_partial(input clk, rst, input [3:0] d, output logic [3:0] q, r); always_ff @(posedge clk or posedge rst) begin if (rst) q <= 0; else begin q <= d; end r <= q; end endmodule
//@ r_gen rst_n clk=2
module r_gen(input clk, rst_n, input [3:0] d, output logic [3:0] q, output logic s); logic a; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {s, a} <= 0; else {s, a} <= {a, 1'b1}; always_ff @(posedge clk or negedge s) if (!s) q <= 4'h3; else q <= q + d; endmodule
//@ r_gated rst_n clk=2
module r_gated(input clk, rst_n, input quiet, input [3:0] d, output logic [3:0] q); wire r = rst_n & ~quiet; always_ff @(posedge clk or negedge r) if (!r) q <= 4'h3; else q <= q + d; endmodule
//@ r_selfclear - clk=2
module r_selfclear(input clk, input [3:0] d, output logic [3:0] q); wire c = q == 4'd11; always_ff @(posedge clk or posedge c) if (c) q <= 0; else q <= q + d; endmodule
//@ r_sync_async_mix rst_n clk=2
module r_sync_async_mix(input clk, rst_n, input [7:0] d, output logic [7:0] a, b, output logic [7:0] c); always_ff @(posedge clk or negedge rst_n) if (!rst_n) a <= 1; else a <= d ^ b; always_ff @(posedge clk) if (!rst_n) b <= 2; else b <= a; always_ff @(negedge clk or negedge rst_n) if (!rst_n) c <= 3; else c <= a + b; endmodule
//@ r_mem rst_n clk=2
module r_mem(input clk, rst_n, input we, input [2:0] a, b, input [7:0] d, output [7:0] o); logic [7:0] m [0:7]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < 8; i++) m[i] <= 8'(i * 3); else if (we) m[a] <= d; assign o = m[b]; endmodule
//@ r_blocking rst clk=2
module r_blocking(input clk, rst, input [3:0] d, output logic [3:0] q, r); always @(posedge clk or posedge rst) if (rst) begin q = 0; r = 0; end else begin q = q + d; r = q ^ r; end endmodule
//@ r_vec_edge rst clk=2
module r_vec_edge(input clk, input [1:0] rst, input [3:0] d, output logic [3:0] q); always @(posedge clk or posedge rst) if (rst[0]) q <= 0; else if (rst[1]) q <= 5; else q <= q + d; endmodule
//@ r_iff rst clk=2
module r_iff(input clk, rst, en, input [3:0] d, output logic [3:0] q); always @(posedge clk iff en or posedge rst) if (rst) q <= 0; else q <= q + d; endmodule
//@ r_clk_in_body rst_n clk=2
module r_clk_in_body(input clk, rst_n, input [3:0] d, output logic [3:0] q, output logic p); always @(posedge clk or negedge rst_n) begin p <= clk; if (!rst_n) q <= 0; else q <= d + {3'b0, clk}; end endmodule
//@ r_data_as_reset - clk=2
module r_data_as_reset(input clk, input [3:0] d, input l, output logic [3:0] q, output logic t); always @(posedge clk or posedge l) if (l) q <= d; else q <= q + 1; always @(posedge l) t <= ~t; endmodule
//@ r_both_edges_rst rst clk=2
module r_both_edges_rst(input clk, rst, input [3:0] d, output logic [3:0] q, output logic [3:0] n); always @(posedge clk or edge rst) if (rst) q <= 1; else q <= q + d; always @(edge rst) n <= n + 1; endmodule
