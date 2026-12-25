interface bus_if(input logic clk); logic [7:0] d; logic v; logic r; modport m(output d, v, input r); modport s(input d, v, output r); endinterface
module prod(bus_if.m b, input [7:0] x); always @* begin b.d <= x + 1; b.v = x[0]; end endmodule
module cons(bus_if.s b, output logic [7:0] y); assign b.r = !b.v; always_ff @(posedge b.v) y <= b.d; endmodule
module dff #(parameter W = 1) (input clk, input [W-1:0] d, output logic [W-1:0] q); always_ff @(posedge clk) q <= d; endmodule
module chk1(input clk, input a); logic seen; always @* seen <= a; always_ff @(posedge clk) if (seen) ; endmodule
module t_h1(input clk, input [7:0] x, output [7:0] y); bus_if b(clk); prod p(.b(b), .x); cons c(.b(b), .y); endmodule
module t_h2(input clk, input [7:0] x, output [7:0] y); bus_if b [2] (clk); prod p0(.b(b[0]), .x); prod p1(.b(b[1]), .x(~x)); wire [7:0] y0, y1; cons c0(.b(b[0]), .y(y0)); cons c1(.b(b[1]), .y(y1)); assign y = y0 ^ y1; endmodule
module t_h3(input clk, input [7:0] x, output [7:0] y); dff u [7:0] (.clk, .d(x), .q(y)); bind t_h3 chk1 c(.clk, .a(x[0])); endmodule
module t_h4(input clk, input [7:0] x, output [7:0] y); struct packed {logic [3:0] a, b;} s; always @* begin s.a <= x[3:0]; s.b <= s.a + 1; end dff #(8) u(.clk, .d(s), .q(y)); endmodule
module t_h5(input clk, input [7:0] x, output [7:0] y); logic [7:0] m [2]; always @* begin m[0] <= x; m[1] <= m[0]; end assign y = m[x[0]]; endmodule
module t_h6(input clk, input [7:0] x, output logic [7:0] y); logic [3:0] g; always @* g[1:0] <= x[1:0]; always @* g[3:2] = {clk, clk} & g[1:0]; always_ff @(posedge g[3]) y <= x; endmodule
module t_h7(input clk, input [7:0] x, output logic [7:0] y); class C; static function [7:0] f(input [7:0] a); return a + 1; endfunction endclass always @* y <= C::f(x); endmodule
module t_h8(input clk, input [7:0] x, output logic [7:0] y); logic [7:0] q; always @* {q[3:0], q[7:4]} <= x; always_ff @(negedge q[0]) y <= q; endmodule
module t_h9(input clk, input [7:0] x, output logic [7:0] y); logic [7:0] q; always @* for (int i = 0; i < 8; i++) q[i] <= x[7-i]; always_ff @(posedge clk) y <= q; endmodule
module t_ha(input clk, input [7:0] x, output logic [7:0] y); logic [7:0] q; logic e; always_latch if (!clk) e <= x[0]; assign q = e ? x : 8'h0; always_ff @(posedge clk, negedge e) if (!e) y <= 0; else y <= q; endmodule
