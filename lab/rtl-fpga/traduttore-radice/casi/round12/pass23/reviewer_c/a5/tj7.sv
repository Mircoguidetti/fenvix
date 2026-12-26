
module tj7(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T={A,A}>>32; assign y=T; assign e=4; endmodule 
