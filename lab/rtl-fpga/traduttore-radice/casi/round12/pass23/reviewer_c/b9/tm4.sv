package q4; localparam X=5; endpackage package r4; localparam X=6; endpackage import q4::X;
module tm4(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import r4::*; assign y=X; assign e=6; endmodule 
