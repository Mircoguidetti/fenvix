
module tj16(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T=1?{A,A}:0; assign y=T; assign e=64'h400000004; endmodule 
