
module tj11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4, C=2; localparam T={C{{A,A}}}; assign y=T>>32; assign e=64'h400000004; endmodule 
