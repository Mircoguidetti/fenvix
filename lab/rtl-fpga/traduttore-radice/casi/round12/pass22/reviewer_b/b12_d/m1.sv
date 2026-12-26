module t(input clk, input [63:0] a, output [63:0] y,e,y1,e1,y2,e2, output [31:0] y3,e3);
localparam A=5, B=7; localparam C={A,B}; assign y=C; assign e={32'd5,32'd7};
localparam int D=5, E=7; localparam F={D,E}; assign y1=F; assign e1={32'd5,32'd7}; assign y2={A,B}; assign e2=e; assign y3=$bits(F); assign e3=64;
endmodule
