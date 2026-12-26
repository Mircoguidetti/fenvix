module c #(parameter [7:0] P=1)(output [31:0] o, output m); assign o=P; assign m=P<0; endmodule
module t(input clk, input a, output [31:0] y,e,y2,e2, output y1,e1); c #(-1) u(y,y1); assign e=255; assign e1=0; c #(300) v(y2,); assign e2=44; endmodule
