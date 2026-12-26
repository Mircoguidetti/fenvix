
module tj5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T=$bits({A,A}); assign y=T; assign e=64; endmodule 
