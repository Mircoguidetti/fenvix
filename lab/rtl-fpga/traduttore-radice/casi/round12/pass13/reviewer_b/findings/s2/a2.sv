module a2(input clk, input [7:0] a, input e, output logic [7:0] q, z, y);
 function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x + 1; f = t; end endfunction
 always @(posedge clk) q <= f(a); always @(posedge clk) if (e) z <= f(q); assign y = f(a|1); endmodule
