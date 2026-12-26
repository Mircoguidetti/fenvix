
module tj15(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam int A=4; localparam T={A,A}; assign y=T; assign e=64'h400000004; endmodule 
