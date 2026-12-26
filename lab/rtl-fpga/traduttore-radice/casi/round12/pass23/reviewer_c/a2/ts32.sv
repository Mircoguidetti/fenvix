package q32; localparam X=5; endpackage package r32; localparam X=9; endpackage
module ts32(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q32::*; import r32::X; localparam Y=X; if(X==9) assign y=Y; else assign y=100; assign e=9; endmodule 
