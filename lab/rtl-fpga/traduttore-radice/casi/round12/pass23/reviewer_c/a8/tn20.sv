
module tn20(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=en?$signed(a[7:0]):b[15:0]; assign e=en?a[7:0]:b; endmodule 
