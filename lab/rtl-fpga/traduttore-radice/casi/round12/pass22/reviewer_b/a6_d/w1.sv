module t(input clk, input [7:0] a, output [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4);
localparam logic [7:0] B=8'hf0; typedef enum logic [15:0] {A=B+8'h20, C} en; assign y=A; assign e='h110; assign y1=C; assign e1='h111;
localparam logic [3:0] W=4'd12; logic [W+4'd8-1:0] v; assign y2=$bits(v); assign e2=20; logic [W+4'd8:0] v2; assign y3=$bits(v2); assign e3=5; assign y4={W+4'd8{1'b1}}; assign e4=15;
endmodule
