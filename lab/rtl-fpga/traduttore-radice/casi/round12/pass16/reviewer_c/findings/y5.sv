module y5(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 function [7:0] f(input [7:0] x); f = x ^ a[7:0]; endfunction
 assign o = f(d);
endmodule
