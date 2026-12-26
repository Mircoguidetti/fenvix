
module tn33(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=(a[7:0]-b[7:0])/2; wire [63:0] zz=64'(a[7:0])-64'(b[7:0]); assign e=zz>>1; endmodule 
