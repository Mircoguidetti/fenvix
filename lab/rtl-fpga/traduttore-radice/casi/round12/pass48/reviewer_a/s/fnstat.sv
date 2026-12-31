
module t(input logic clk, rst, en, input logic [31:0] a, b, input logic [3:0] i, j, output logic [31:0] y);
function [31:0] f; input [31:0] x; integer k; begin f = 0; for (k = 0; k < 32; k = k + 1) f[31-k] = x[k]; end endfunction assign y = f(a);
endmodule
