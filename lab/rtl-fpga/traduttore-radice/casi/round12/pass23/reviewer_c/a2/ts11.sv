package q11; localparam X=5; endpackage package r11; import q11::*; export q11::X; localparam Z=X; endpackage
module ts11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import r11::X; assign y=X; assign e=5; endmodule 
