package q7; localparam X=5; endpackage package r7; import q7::*; export q7::*; localparam Y=X; endpackage package s7; import r7::*; localparam Z=X+Y; endpackage
module tm7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); import s7::*; assign y=Z; assign e=10; endmodule 
