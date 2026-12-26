
module tj18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T={A,A}|64'd0; assign y=T; assign e=64'h400000004; endmodule 
