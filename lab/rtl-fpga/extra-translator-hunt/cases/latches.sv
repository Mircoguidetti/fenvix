//@ l_simple - clk=2
module l_simple(input clk, input en, input [3:0] d, output logic [3:0] q); always_latch if (en) q = d; endmodule
//@ l_clk - clk=2
module l_clk(input clk, input [3:0] d, output logic [3:0] q, r); always_latch if (clk) q = d; always_ff @(posedge clk) r <= q; endmodule
//@ l_clkn - clk=2
module l_clkn(input clk, input en, input [3:0] d, output logic [3:0] q, r); always_latch if (!clk && en) q = d; always_ff @(posedge clk) r <= q + 1; endmodule
//@ l_pair - clk=2
module l_pair(input clk, input [3:0] d, output logic [3:0] m, s); always_latch if (!clk) m = d + s; always_latch if (clk) s = m; endmodule
//@ l_nba - clk=2
module l_nba(input clk, input en, input [3:0] d, output logic [3:0] q); always @(*) if (en) q <= d; endmodule
//@ l_reset rst_n clk=2
module l_reset(input clk, rst_n, input en, input [3:0] d, output logic [3:0] q); always_latch if (!rst_n) q = 0; else if (en) q = d; endmodule
//@ l_case - clk=2
module l_case(input clk, input [1:0] s, input [3:0] a, b, output logic [3:0] q, w); always @* case (s) 0: q = a; 1: begin q = b; w = a; end 2: w = b; endcase endmodule
//@ l_chain - clk=2
module l_chain(input clk, input e1, e2, input [3:0] d, output logic [3:0] a, b, c); always_latch if (e1) a = d; always_latch if (e2) b = a + 1; always_latch if (e1 & e2) c = b ^ a; endmodule
//@ l_en_from_reg - clk=2
module l_en_from_reg(input clk, input [3:0] d, output logic [3:0] q, output logic [1:0] c); always_ff @(posedge clk) c <= c + 1; always_latch if (c == 2) q = d; endmodule
//@ l_regfile - clk=2
module l_regfile(input clk, input we, input [1:0] a, b, input [7:0] d, output [7:0] o); logic [7:0] m [0:3]; logic [7:0] dq; logic [3:0] en; always_ff @(posedge clk) dq <= d; always_latch if (!clk) for (int i = 0; i < 4; i++) en[i] = we && a == 2'(i); always_latch for (int i = 0; i < 4; i++) if (clk && en[i]) m[i] = dq; assign o = m[b]; endmodule
//@ l_array_dyn - clk=2
module l_array_dyn(input clk, input we, input [1:0] a, b, input [7:0] d, output [7:0] o); logic [7:0] m [0:3]; always @* if (we) m[a] = d; assign o = m[b]; endmodule
//@ l_partial_struct - clk=2
module l_partial_struct(input clk, input e, f, input [7:0] d, output logic [7:0] o); typedef struct packed { logic [3:0] h, l; } t; t s; always_latch begin if (e) s.h = d[7:4]; if (f) s.l = d[3:0] ^ d[7:4]; end assign o = s; endmodule
//@ l_loopback - clk=2
module l_loopback(input clk, input e, input [3:0] d, output logic [3:0] q, output logic [3:0] r); always_latch if (e) q = d ^ r; always_ff @(posedge clk) r <= q; endmodule
//@ l_sr - clk=2
module l_sr(input clk, input s, r, output logic q); always_latch if (s) q = 1; else if (r) q = 0; endmodule
//@ l_nor_sr - clk=2
module l_nor_sr(input clk, input s, r, output q, qn); assign q = ~(r | qn); assign qn = ~(s | q); endmodule
//@ l_two_clk - clk=2,clk2=6@1
module l_two_clk(input clk, clk2, input [3:0] d, output logic [3:0] q, r); always_latch if (clk2) q = d; always_ff @(posedge clk) r <= q + r; endmodule
//@ l_ternary - clk=2
module l_ternary(input clk, input e, input [3:0] d, output [3:0] q, output logic [3:0] p); assign q = e ? d : q; always_ff @(posedge clk) p <= q; endmodule
//@ l_wide - clk=2
module l_wide(input clk, input e, input [6:0] i, input [79:0] d, output logic [79:0] q); always_latch if (e) q[i % 72 +: 8] = d[7:0]; endmodule
