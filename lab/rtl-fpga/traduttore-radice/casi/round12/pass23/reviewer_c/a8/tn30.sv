
module tn30(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; assign y=s<b[7:0]; assign e=a[7:0]<b[7:0]; endmodule 
