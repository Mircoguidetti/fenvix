
module tj24(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T=64'({A,A}); assign y=T; assign e=64'h400000004; endmodule 
