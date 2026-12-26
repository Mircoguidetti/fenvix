module c #(parameter P=8'd5, parameter Q={P,P})(output [31:0] o,b); assign o=Q; assign b=$bits(Q); endmodule
module t(input clk, input a, output [31:0] y,e,y1,e1,y2,e2,y3,e3); c u(y,y1); assign e='h505; assign e1=16; c #(4'd3) v(y2,y3); assign e2='h33; assign e3=8; endmodule
