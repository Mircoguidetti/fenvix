module t(input clk, input [7:0] a, output [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5);
localparam int A=2.5; localparam int B=-2.5; localparam integer C=7/2.0; localparam int D=$rtoi(2.9); localparam int E1=$ceil(10/4.0); localparam int F=int'(3.49999);
assign y=A+a; assign e=3+a; assign y1=B; assign e1=-3; assign y2=C; assign e2=4; assign y3=D; assign e3=2; assign y4=E1; assign e4=3; assign y5=F; assign e5=3;
endmodule
