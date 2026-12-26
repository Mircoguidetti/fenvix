package p2; parameter A=4; localparam T={A,A}; endpackage
module tj2(input clk, en, input [15:0] a, b, output logic [63:0] y, e); assign y=p2::T; assign e=64'h400000004; endmodule 
