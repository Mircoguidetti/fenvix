package q5; typedef logic [7:0] T; endpackage package r5; typedef logic [3:0] T; endpackage
module ts5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q5::*; import r5::T; T z; assign z=a; assign y=z; assign e=a[3:0]; endmodule 
