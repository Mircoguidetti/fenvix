module c #(parameter bit signed [7:0] P=5, parameter int unsigned U=0, parameter byte B="A", parameter time T=1)(output [31:0] o,b); assign o=P; assign b=U-1>0? B:T; endmodule
module t(input clk, input a, output [31:0] y,e,y1,e1); c #(200,.U(0)) u(y,y1); assign e=-56; assign e1=65; endmodule
