
module tn14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=(a[7:0]+b[7:0])>>1; assign e=(16'(a[7:0])+16'(b[7:0]))>>1; endmodule 
