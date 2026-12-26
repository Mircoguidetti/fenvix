
module tj22(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T={A,A}; localparam U=T; assign y=U; assign e=64'h400000004; endmodule 
