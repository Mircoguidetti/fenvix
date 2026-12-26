package q9; localparam X=5; typedef logic [X-1:0] T; endpackage
module tm9(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam X=9; q9::T v; assign v=a; assign y=v; assign e=a[4:0]; endmodule 
