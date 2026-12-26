package q2; localparam X=5; endpackage package r2; localparam X=9; endpackage
module ts2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q2::*; import r2::X; assign y=X; assign e=9; endmodule 
