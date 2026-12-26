// loops that Verilator keeps as loops also in the model of a customer
module f3a (input [4:0] a, b, output [7:0] f); assign f = a + rev(b);
function [4:0] rev; input [4:0] g; integer i; begin i = 0; while (i < 5) begin rev[i] = g[4-i]; i = i + 1; end end endfunction endmodule
module f3b (input [4:0] a, b, input [2:0] n, output [7:0] f); assign f = a + rev(b, n);
function [4:0] rev; input [4:0] g; input [2:0] n; integer i; for (i = 0; i < 5; i = i + 1) rev[(i + n) % 5] = g[i]; endfunction endmodule
module f3c (input clk, input [4:0] a, b, input [2:0] n, output reg f); always @(posedge clk) f <= rot(b, n) == a;
function [4:0] rot; input [4:0] g; input [2:0] n; integer i; for (i = 0; i < 5; i = i + 1) rot[(i + n) % 5] = g[i]; endfunction endmodule
module f3d (input clk, input [99:0] d, input [6:0] a, output reg f); always @(posedge clk) f <= par(d) == a;
function [6:0] par; input [99:0] g; integer i; begin par[6:0] = 0; for (i = 0; i < 100; i = i + 1) par[i % 7] = par[i % 7] ^ g[i]; end endfunction endmodule
module f3e (input clk, input [99:0] d, input [6:0] a, output reg f); always @(posedge clk) f <= par(d) == a;
function [6:0] par; input [99:0] g; integer i, j; for (i = 0; i < 7; i = i + 1) begin par[i] = 0; for (j = 0; j < 14; j = j + 1) par[i] = par[i] ^ g[i + 7 * j]; end endfunction endmodule
module f3f (input clk, input [3:0] w, input [7:0] d, output reg [7:0] q); reg [7:0] m [0:15]; always @(posedge clk) begin m[bin(w)] <= d; q <= m[w]; end
function [3:0] bin; input [3:0] g; integer i; begin bin[3] = g[3]; for (i = 2; i >= 0; i = i-1) bin[i] = bin[i+1] ^ g[i]; end endfunction endmodule
module f3g (input clk, input [99:0] d, input [6:0] a, output reg f); always @(posedge clk) f <= par(d) == a;
function [6:0] par; input [99:0] g; integer i; for (i = 0; i < 100; i = i + 1) if (i < 7) par[i] = g[i]; else par[i % 7] = par[i % 7] ^ g[i]; endfunction endmodule
