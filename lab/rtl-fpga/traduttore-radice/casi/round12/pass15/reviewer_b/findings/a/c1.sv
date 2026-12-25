module t_mout(input clk, input [3:0] a, output [7:0] y); logic [7:0] m [4]; assign m[0]=1; assign m[1]=2; assign m[2]=3; assign m[3]=4; assign y = m[a[1:0]] + a; endmodule
module t_comborder(input clk, input a, b, output logic [3:0] n); wire c = a & b; initial n = 0; always @(posedge c) n <= n + 1; endmodule
module t_glitch(input clk, input d, output logic [7:0] n); logic q; initial n = 0; always_ff @(posedge clk) q <= d; wire p = q & ~d; always_ff @(posedge p) n <= n + 1; endmodule
module t_xprop(input clk, input [7:0] d, input s, output logic [7:0] y); always_comb begin y = 'x; if (s) y = d; end endmodule
module t_xcase(input clk, input [1:0] s, input [7:0] d, output logic [7:0] y, output logic e); always_comb begin case (s) 0: y = d; 1: y = ~d; default: y = 8'bx; endcase e = (y === 8'bx); end endmodule
module t_casexz(input clk, input [3:0] s, output logic [2:0] y); always_comb casex (s) 4'b1xx0: y = 1; 4'bz1x1: y = 2; 4'b00??: y = 3; default: y = 4; endcase endmodule
module t_onlyclkinit(input clk, output logic [3:0] y); logic [3:0] c; initial begin c = 3; c = c + 2; end always_ff @(posedge clk) c <= c + 1; assign y = c; endmodule
module t_nbacomb(input clk, input [7:0] a, output logic [7:0] y, q); logic [7:0] t; always @* begin t <= a; y <= t + 1; end always_ff @(posedge clk) q <= y; endmodule
module t_senslist(input clk, input [7:0] a, b, output logic [7:0] y); always @(a) y = a + b; endmodule
module t_tasktrace(input clk, input [7:0] a, output logic [7:0] y); task inc(inout [7:0] v, input [7:0] k); begin v = v + k; v = v + k; end endtask always_ff @(posedge clk) begin y = a; inc(y, y); end endmodule
module t_shadow(input clk, input [7:0] a, output logic [7:0] y); int i; always_comb begin y = 0; for (int i = 0; i < 4; i++) begin int k; k = i; for (int i = 0; i < 2; i++) k += a[i]; y += k; end end endmodule
module t_xorinit(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] s = 8'hFF, t = s; always_ff @(posedge clk) begin s <= s ^ a; t <= t + s; end assign y = t; endmodule
module t_dyn(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] q[$]; always_comb begin q = {}; q.push_back(a); y = q.size(); end endmodule
module t_real(input clk, input [7:0] a, output logic [7:0] y); assign y = $rtoi(a * 0.5); endmodule
module t_sysf(input clk, input [7:0] a, input signed [7:0] b, output logic [31:0] y, z, w); assign y = $bits(a) + $countones(a); assign z = $onehot(a) + 2*$onehot0(a); assign w = $clog2(a) + $signed(b); endmodule
module t_past(input clk, input [7:0] a, input e, output logic [7:0] y); always_ff @(posedge clk) y <= $past(a, 2, e); endmodule
module t_fork(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) fork y[3:0] <= a[3:0]; y[7:4] <= a[7:4] + 1; join endmodule
module t_nested(input clk, input [7:0] a, output logic [7:0] y); module inn(input [7:0] x, output [7:0] z); assign z = x + 1; endmodule inn u(a, y); endmodule
module t_alias(input clk, input [7:0] a, output [7:0] y); wire [7:0] b; wire [3:0] lo; alias b[3:0] = lo; assign b = a; assign y = {4'd0, lo}; endmodule
module t_hier(input clk, input [7:0] a, output [7:0] y); if (1) begin : g logic [7:0] k; end always_comb g.k = a; assign y = g.k; endmodule
module t_disable(input clk, input [7:0] a, output logic [7:0] y); always_comb begin : b y = 0; for (int i = 0; i < 8; i++) begin : l if (a[i]) disable b; y = y + 1; end end endmodule
module t_tri(input clk, input [7:0] a, b, input ea, eb, output [7:0] y); wire [7:0] w; assign w = ea ? a : 'z; assign w = eb ? b : 'z; assign y = w; endmodule
module t_minmax(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] m[4]; always_comb begin foreach (m[i]) m[i] = a >> i; y = m.sum(); end endmodule
module t_wbit(input clk, input [2:0] i, input d, output logic [5:0] y); always_ff @(posedge clk) y[i] <= d; endmodule
module t_rout(input clk, input [2:0] i, input [5:0] d, output logic y); assign y = d[i]; endmodule
module t_mrout(input clk, input [2:0] i, input [7:0] d, output logic [7:0] y); logic [7:0] m[5]; always_ff @(posedge clk) if (i < 5) m[i] <= d; assign y = m[i]; endmodule
