package p3; parameter A=4; endpackage
module tj3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam T={p3::A,p3::A}; assign y=T; assign e=64'h400000004; endmodule 
