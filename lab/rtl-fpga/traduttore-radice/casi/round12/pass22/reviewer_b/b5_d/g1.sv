module c #(parameter signed P=1)(output [31:0] o, output m, output [31:0] b); assign o=P; assign m=P<0; assign b=$bits(P); endmodule
module t(input clk, input a, output [31:0] y,e,y2,e2, y3,e3,y5,e5, output y1,e1,y4,e4); c #(4'hf) u(y,y1,y2); assign e=-1; assign e1=1; assign e2=4; c #(.P(8'd200)) v(y3,y4,y5); assign e3=-56; assign e4=1; assign e5=8; endmodule
