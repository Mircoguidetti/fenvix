
module tj13(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam A=4; localparam T={A[7:0],A[7:0]}; assign y=T; assign e=16'h0404; endmodule 
