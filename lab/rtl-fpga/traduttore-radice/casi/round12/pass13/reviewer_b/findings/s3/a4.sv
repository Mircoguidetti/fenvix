module a4(input clk, input [7:0] a, input e, output logic [7:0] q, z);
 function [7:0] f(input [7:0] x); reg [7:0] t; integer i; begin t = 0; if (x[0]) for (i=0;i<8;i=i+1) t[i] = x[7-i]; f = t; end endfunction
 always @(posedge clk) if (e) q <= f(a); always @* begin z = 0; if (e) z = f(q); end endmodule
