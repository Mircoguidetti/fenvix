
module tj10(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4, C=2; localparam T={C{A}}; assign y=T; assign e=64'h400000004; endmodule 
