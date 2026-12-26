
module tn15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=16'((a[7:0]+b[7:0])>>1); assign e=8'(a[7:0]+b[7:0])>>1; endmodule 
