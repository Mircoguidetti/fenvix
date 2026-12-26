
module tx11(input clk, en, input [15:0] a, b, output logic [63:0] y, e); localparam int A[3]='{1,2,3}; localparam T={A[0],A[1]}; assign y=T; assign e=64'h100000002; endmodule 
