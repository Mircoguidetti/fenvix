module c #(parameter P='1)(output [39:0] o,b); assign o=P; assign b=$bits(P); endmodule
module t(input clk, output [39:0] y,e,y1,e1); c u(y,y1); assign e=1; assign e1=1; endmodule
