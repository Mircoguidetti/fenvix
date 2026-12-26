
module tn17(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=a[7:0]+b[7:0]>8'hff; assign e=0; endmodule 
