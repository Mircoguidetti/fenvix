module t(input clk, input [7:0] a, b, input [2:0] c, output logic [7:0] y, l);
function [7:0] f(input [7:0] x, input [2:0] n);
 logic [7:0] m[4];
 if (n[0]) m[n[2:1]] = x;
 if (n[0]) f = m[n[2:1]]; else f = x;
endfunction
always_comb y = f(a, c);
always_latch if (!clk) l = f(b, c);
endmodule
