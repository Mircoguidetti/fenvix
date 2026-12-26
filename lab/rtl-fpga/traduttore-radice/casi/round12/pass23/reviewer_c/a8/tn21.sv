
module tn21(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic signed [7:0] s; assign s=a; assign y=en?s:'1; assign e=en?64'(a[7:0]):'1; endmodule 
