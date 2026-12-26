
module tj19(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; assign y={A,A}; assign e=64'h400000004; endmodule 
