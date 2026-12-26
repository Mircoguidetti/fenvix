package q3; localparam X=5; endpackage package r3; localparam X=9; endpackage module n3 import q3::*; import r3::X; #(parameter P=X)(output [7:0] o); assign o=P; endmodule
module ts3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o; n3 u(o); assign y=o; assign e=9; endmodule 
