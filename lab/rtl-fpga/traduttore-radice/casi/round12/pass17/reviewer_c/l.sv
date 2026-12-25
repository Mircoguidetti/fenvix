//--- l1
module t(input clk, input x, input [3:0] d, output logic y, z); function logic f(input x); logic t = 0; if (x) t = 1; return t; endfunction assign y = f(x); always_ff @(posedge clk) z <= f(d[0]); endmodule
//--- l2
module t(input clk, input x, input [3:0] d, output logic y, z); function logic f(input x); static logic t = 0; if (x) t = 1; return t; endfunction assign z = 0; always_ff @(posedge clk) y <= f(d[0]); endmodule
//--- l3
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); always_ff @(posedge clk) begin static logic [3:0] n = 3; n = n + d; y <= n; end assign z = 0; endmodule
//--- l4
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); always_comb begin static logic f = 0; if (d[0]) f = 1; y = {4{f}}; end assign z = 0; endmodule
//--- l5
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); always_comb begin logic f = 0; if (d[0]) f = 1; y = {4{f}}; end assign z = 0; endmodule
//--- l6
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); always_comb begin automatic logic f = 0; if (d[0]) f = 1; y = {4{f}}; end assign z = 0; endmodule
//--- l7
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); function [3:0] f(input [3:0] a); reg [3:0] c; begin if (a[0]) c = a; f = c; end endfunction assign y = f(d); always @(posedge clk) z <= f(d ^ 1); endmodule
//--- l8
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); task tk(input [3:0] a, output [3:0] b); reg [3:0] c; begin c = c + a; b = c; end endtask always @(posedge clk) begin : p reg [3:0] v; tk(d, v); y <= v; end assign z = 0; endmodule
//--- l9
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); always_ff @(posedge clk) begin logic [3:0] n = 3; n = n + d; y <= n; end assign z = 0; endmodule
//--- l10
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); function logic [3:0] f(input [3:0] a); int c = 0; for (int i = 0; i < 4; i++) c += a[i]; f = c; endfunction assign y = f(d); assign z = 0; endmodule
//--- l11
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); function logic [3:0] f(input [3:0] a); f[a[1:0]] = 1; endfunction assign y = f(d); assign z = 0; endmodule
//--- l12
module t(input clk, input x, input [3:0] d, output logic [3:0] y, z); task tk(input [3:0] a); logic [3:0] c = 0; c = c + a; y <= c; endtask always @(posedge clk) tk(d); assign z = 0; endmodule
