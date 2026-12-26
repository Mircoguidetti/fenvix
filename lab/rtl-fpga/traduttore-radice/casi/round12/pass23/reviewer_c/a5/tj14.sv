
module tj14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T={$clog2(A),A}; assign y=T; assign e=64'h200000004; endmodule 
