module lf(input [7:0] a, output logic [7:0] q); assign q = a + 1; endmodule
module t_xr(input clk, input [7:0] a, b, input s, output [15:0] bad, output [7:0] y);
 for (genvar i = 0; i < 2; i++) begin : g logic [7:0] v; assign v = i ? b : a; lf u(.a(v), .q()); wire [7:0] c = i ? a : b; end
 wire [7:0] a1 = a + 1, b1 = b + 1;
 assign y = g[0].v ^ g[1].v;
 assign bad = {(g[0].v ^ g[1].v) != (a ^ b), (g[0].v == g[1].v) != (a == b), (g[0].v - g[1].v) != 32'(a) - 32'(b), (s ? g[0].v : g[1].v) != (s ? a : b), (g[0].v & ~g[1].v) != (a & ~b), (g[0].v | g[1].v) != (a | b),
  (g[0].v < g[1].v) != (a < b), (g[0].u.q ^ g[1].u.q) != (a1 ^ b1), (g[0].u.q == g[1].u.q) != (a == b), (g[0].v && !g[1].v) != (a != 0 && b == 0), {g[0].v[0], g[1].v[1]} != {a[0], b[1]}, (s ? g[0].u.q : g[1].u.q) != (s ? a1 : b1), (g[0].v != g[1].v) != (a != b), ({g[0].v[3:0], g[1].v[3:0]}) != {a[3:0], b[3:0]}, (g[0].c >= g[0].v) != (b >= a), (g[1].v & g[0].v) != (a & b)}; endmodule
module t_xr2(input clk, input [7:0] a, b, input s, output logic [7:0] y, z, w, output [3:0] bad);
 for (genvar i = 0; i < 2; i++) begin : g logic [7:0] v; assign v = i ? b : a; logic [7:0] r; always_ff @(posedge clk) r <= v; end
 always_comb begin case (1'b1) (g[0].v > g[1].v): y = 1; (g[1].v > g[0].v): y = 2; default: y = 3; endcase end
 always_comb begin if (g[0].v[0]) z = 1; else if (g[1].v[0]) z = 2; else z = 0; end
 always_comb begin case (a[1:0]) 0: w = g[0].v; 1: w = g[1].v; 2: w = g[0].v; default: w = g[1].v; endcase end logic f; always_ff @(posedge clk) f <= $past(g[0].v) == $past(g[1].v); logic [7:0] pa, pb; logic h; always_ff @(posedge clk) begin pa <= a; pb <= b; h <= pa == pb; end
 assign bad = {f != h, y != (a > b ? 1 : b > a ? 2 : 3), z != (a[0] ? 1 : b[0] ? 2 : 0), w != (a[0] ? b : a)}; endmodule
module t_loc(input clk, input [7:0] a, b, output logic [7:0] y, z, output bad); logic [7:0] pa, pb, g, h; 
 always_ff @(posedge clk) begin : p1 logic [7:0] t; t = a; y <= $past(t); end always_ff @(posedge clk) begin : p2 logic [7:0] t; t = b; z <= $past(t); end always_ff @(posedge clk) begin pa <= a; pb <= b; end assign bad = 0; endmodule
module t_asg(input clk, input rst, input [3:0] a, b, output logic [3:0] err, output bad); logic [3:0] e; logic r2; always_ff @(posedge clk) begin r2 <= rst; end
 for (genvar i = 0; i < 4; i++) begin : ln wire rq = a[i]; wire gn = b[i]; assert property (@(posedge clk) disable iff (rst) rq |-> gn) else err[i] <= 1; always_ff @(posedge clk) if (!rst && a[i] && !b[i]) e[i] <= 1; end assign bad = err != e; endmodule
module t_asg2(input clk, input rst, input [3:0] a, b, output logic [3:0] err, output bad); logic [3:0] e, pa, pr;
 for (genvar i = 0; i < 4; i++) begin : ln wire rq = a[i]; wire gn = b[i]; assert property (@(posedge clk) rq |=> gn) else err[i] <= 1; logic f; always_ff @(posedge clk) begin f <= 1; pa[i] <= a[i]; if (f && pa[i] && !b[i]) e[i] <= 1; end end assign bad = err != e; endmodule
