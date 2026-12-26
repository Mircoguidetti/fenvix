package q10; localparam X=5; endpackage package r10; localparam X=9; endpackage package s10; import q10::*; import r10::X; localparam Y=X; endpackage
module ts10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=s10::Y; assign e=9; endmodule 
