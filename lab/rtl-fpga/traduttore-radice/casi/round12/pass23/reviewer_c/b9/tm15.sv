package q15; interface class I; endclass localparam X=1; endpackage package r15; int X; endpackage
module tm15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import q15::*; assign y=X; assign e=1; endmodule 
