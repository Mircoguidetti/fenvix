//--- g1
module t(input clk, input d, output logic q); logic div, dr; always @(posedge clk) div = ~div; always @(posedge clk) dr <= d; always @(posedge div) q <= dr; endmodule
//--- g2
module t(input clk, input d, output logic q); logic div, dr; always @(posedge clk) div <= ~div; always @(posedge clk) dr <= d; always @(posedge div) q <= dr; endmodule
//--- g3
module t(input clk, input d, e, output logic [3:0] q); logic en; wire g = clk & en; always @(posedge clk) en <= e; always @(posedge g) q <= q + 1; endmodule
//--- g4
module t(input clk, input d, output logic q, r); wire c2 = clk; logic a; always @(posedge clk) a <= d; always @(posedge c2) q <= a; wire c3 = ~clk; always @(negedge c3) r <= a; endmodule
//--- g5
module t(input clk, input [3:0] c, input d, output logic [3:0] q); always @(posedge c) q <= q + 1; endmodule
//--- g6
module t(input clk, input [1:0] a, input [7:0] d, input w1, w2, output logic [7:0] q); logic [7:0] m [4]; always @(posedge clk) if (w1) m[a] <= d; always @(posedge clk) if (w2) m[a] <= ~d; assign q = m[a]; endmodule
//--- g7
module t(input clk, input d, output logic q, r); logic s; always @(posedge clk) begin s = d; q <= s; end always @(posedge clk) r <= s; endmodule
//--- g8
module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] a, b; always_comb begin b = a + 1; end always_comb a = d; always_ff @(posedge clk) o <= b; endmodule
//--- g9
module t(input clk, input rst, input [3:0] d, output logic [3:0] o, p); always_ff @(posedge clk or posedge rst) if (rst) o <= 0; else o <= d; always_ff @(posedge clk or posedge rst) if (rst) p <= o; else p <= d; endmodule
//--- g10
module t(input clk, input [3:0] d, output logic [3:0] o); logic r = 0; always_ff @(posedge clk) r <= 1; always_ff @(posedge clk or negedge r) if (!r) o <= 5; else o <= d; endmodule
//--- g11
module t(input clk, input [3:0] d, output logic [3:0] o); logic [3:0] k = 3; initial o = k; initial k = 7; always_ff @(posedge clk) o <= o + d; endmodule
//--- g12
module t(input clk, input [3:0] d, output logic [3:0] o); integer n; logic [7:0] m [8]; initial for (n = 0; n < 8; n = n + 1) m[n] = n * 3; always_ff @(posedge clk) begin m[d[2:0]] <= m[d[2:0]] + 1; o <= m[d[2:0]]; end endmodule
//--- g13
module t(input clk, input [3:0] d, output logic [3:0] o); always @(posedge clk) begin : b reg [3:0] t; t = t + d; o <= t; end endmodule
//--- g14
module t(input clk, input [3:0] d, output logic [3:0] o); logic en; always_latch if (!clk) en = d[0]; wire gc = clk & en; always @(posedge gc) o <= d; endmodule
//--- g15
module t(input clk, clk_b, input [3:0] d, input s, output logic [3:0] o); wire c = s ? clk : clk_b; always @(posedge c) o <= d; endmodule
//--- g16
interface bus(input logic clk); logic v, r; logic [7:0] d; modport m(output v, d, input r, clk); modport s(input v, d, clk, output r); endinterface
module pr(bus.m b, input [7:0] x); always_ff @(posedge b.clk) if (!b.v || b.r) begin b.v <= x[0]; b.d <= x; end endmodule
module co(bus.s b, output logic [7:0] y); assign b.r = ~y[0] | y[3]; always_ff @(posedge b.clk) if (b.v && b.r) y <= y + b.d; endmodule
module t(input clk, input [7:0] x, output [7:0] y); bus b(clk); pr p(b, x); co c(b.s, y); endmodule
//--- g17
package pk; typedef enum logic [1:0] {I, R, D} st_t; typedef struct packed {st_t s; logic [5:0] c;} sr_t; function automatic sr_t nx(sr_t x, logic g); nx = x; unique case (x.s) I: if (g) nx.s = R; R: begin nx.c = x.c + 1; if (&x.c[2:0]) nx.s = D; end D: nx = '{s: I, c: '0}; default: nx = '0; endcase endfunction endpackage
module t import pk::*; (input clk, input rst_n, input g, output sr_t o); sr_t q; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '0; else q <= nx(q, g); assign o = q; endmodule
