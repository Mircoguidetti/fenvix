module t(input clk, input [63:0] a, output [63:0] y,e,output y1,e1); parameter A=5; localparam B=6; assign y=a^{A,B}; assign e=a^{32'd5,32'd6}; assign y1={A,B}>64'd9; assign e1=1; endmodule
