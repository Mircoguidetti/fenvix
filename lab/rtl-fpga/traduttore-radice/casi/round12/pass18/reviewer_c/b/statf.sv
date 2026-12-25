module t(input clk, input [7:0] a, output logic [7:0] y, z);
 function [7:0] f(input [7:0] x); reg [7:0] c; begin c = x; f = c + 1; end endfunction
 function [7:0] g(input [7:0] x); integer i; begin g = 0; for (i=0;i<8;i=i+1) g = g + x[i]; end endfunction
 assign y = f(a); assign z = g(~a) + f(3); endmodule
