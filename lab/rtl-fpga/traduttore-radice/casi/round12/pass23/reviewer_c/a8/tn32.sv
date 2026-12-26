
module tn32(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=a[7:0]-b[7:0]<0; assign e=0; endmodule 
