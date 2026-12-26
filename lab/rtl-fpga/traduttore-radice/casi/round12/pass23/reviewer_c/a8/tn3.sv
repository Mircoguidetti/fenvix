
module tn3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic logic [15:0] f(input logic [15:0] q); return q; endfunction assign y=f(a[7:0]+b[7:0]); assign e=16'(a[7:0])+16'(b[7:0]); endmodule 
