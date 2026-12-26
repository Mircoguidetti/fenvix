
module tn18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=a[7:0]+b[7:0]>255; assign e=(17'(a[7:0])+b[7:0])>17'd255; endmodule 
