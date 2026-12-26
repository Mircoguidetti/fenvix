package q5; localparam X=5; endpackage package r5; localparam X=6; endpackage
module tm5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q5::X; import r5::*; assign y=X; assign e=5; endmodule 
