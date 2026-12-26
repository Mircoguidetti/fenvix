package q7; localparam X=5; endpackage package r7; localparam X=9; endpackage
module ts7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q7::*; import r7::X; assign y=a[X]; assign e=a[9]; endmodule 
