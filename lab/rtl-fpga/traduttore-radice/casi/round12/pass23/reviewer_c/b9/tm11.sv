package q11; localparam X=5; endpackage package r11; localparam X=6; endpackage module z11 import q11::*; (output [7:0] o); import r11::X; assign o=X; endmodule
module tm11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o; z11 u(o); assign y=o; assign e=6; endmodule 
