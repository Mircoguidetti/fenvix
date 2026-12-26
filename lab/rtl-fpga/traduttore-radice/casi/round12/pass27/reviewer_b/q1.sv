// what starts what: functions in event lists, hierarchical events, generate blocks
module c1(input clk, ck, input [3:0] a, output logic [3:0] o, q, r);
function automatic logic pick(input logic [3:0] v); return v[a[1:0]] ; endfunction
logic [3:0] d; always_ff @(posedge clk) d <= d + 1;
always_ff @(posedge pick(d)) o <= o + 1;
always_ff @(posedge d[a[1:0]]) q <= q + 1;
always_ff @(negedge d[a[3:2]] or posedge ck) r <= r + a;
endmodule
module c2(input clk, ck, input [3:0] a, output logic [3:0] o, q, r);
logic [3:0] m [0:3]; always_ff @(posedge clk) m[a[1:0]] <= a;
always @(m[a[3:2]]) o = o + 1;
always_ff @(posedge m[1][2] iff a[0]) q <= q + 1; always @(posedge ck) r <= m[a[1:0]];
endmodule
module c3(input clk, ck, input [3:0] a, output logic [3:0] o, q, r);
if (1) begin : g logic c; logic [3:0] n; always_ff @(posedge clk) {c, n} <= n + a; end
always_ff @(posedge g.c) o <= g.n; always_ff @(negedge g.n[2] iff !g.c) q <= q + g.n; always_latch if (g.c & ck) r = g.n;
endmodule
module c4(input clk, ck, input [3:0] a, output logic [3:0] o, q, r);
struct packed {logic x; logic [2:0] y;} s; always_ff @(posedge clk iff !s.x or posedge a[3]) if (a[3]) s <= 0; else s <= s + 3'd3;
always_ff @(edge s.x) o <= o + 1; always_ff @(posedge s.x, negedge s.y[0]) q <= q ^ a; always_comb r = s ^ o;
endmodule
module c5(input clk, ck, input [3:0] a, output logic [3:0] o, q, r);
logic e; always_ff @(negedge clk) e <= a[0]; wire g = clk && e; logic e2; always_latch if (!g) e2 = a[1]; wire g2 = g & e2; logic e3; always_latch if (!ck) e3 = a[2] ^ e2; wire g3 = ck & e3;
always_ff @(posedge g2) o <= o + 1; always_ff @(negedge g2) q <= o; always_ff @(posedge g3) r <= o + q;
endmodule
module c6(input clk, ck, input [3:0] a, output logic [3:0] o, q, r);
logic [1:0] cdiv; always @(posedge clk) cdiv = cdiv + 1; wire c4 = cdiv[1]; always @(posedge c4) o <= a; always @(posedge cdiv[0]) q <= o + cdiv; always @(posedge clk) r <= cdiv + o;
endmodule
module c7(input clk, ck, input [3:0] a, output logic [3:0] o, q, r);
logic s; always_ff @(posedge clk or posedge s) if (s) s <= 0; else s <= a[0]; always_ff @(posedge s) o <= o + 1; always_ff @(negedge s) q <= q + 1; always_ff @(posedge ck) r <= {r[2:0], s};
endmodule
module c8(input clk, ck, input [3:0] a, output logic [3:0] o, q, r);
always @(a or posedge clk) o <= o + 1; always @(a, ck) q = a + ck; always @(posedge clk or a[2]) r <= q;
endmodule
