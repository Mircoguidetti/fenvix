
module tj12(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T={A+1,A*2}; assign y=T; assign e=64'h500000008; endmodule 
