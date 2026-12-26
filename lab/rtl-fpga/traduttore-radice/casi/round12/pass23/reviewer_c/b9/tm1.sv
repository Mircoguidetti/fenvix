package q1; localparam X=5; endpackage localparam X=3;
module tm1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q1::*; assign y=X; assign e=5; endmodule 
