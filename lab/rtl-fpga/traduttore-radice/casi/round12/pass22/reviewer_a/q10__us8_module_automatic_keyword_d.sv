// us8 module `automatic` keyword default lifetime
module automatic t(input clk, input [7:0] a, output logic [7:0] g, h); function [7:0] f(input [7:0] x); f = 3; if (x[0]) f = x; endfunction always_ff @(posedge clk) g <= f(a); always_ff @(posedge clk) h <= a[0] ? a : 3; endmodule
