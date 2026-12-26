module c(input [15:0] i, output [15:0] o); assign o=i; endmodule
module t(input clk, input [7:0] a, input c, output [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5);
wire [15:0] w1,w2,w3; c u1(a+a,w1); c u2(.i(c?a+a:~a),.o(w2)); c u3(.i(a<<c),.o(w3)); assign y={w1}; assign e={15'd0,a,1'b0}; assign y1=w2; wire [15:0] z=c?{7'd0,a,1'b0}:~{8'd0,a}; assign e1=z; assign y2=w3; assign e2=c?{a,1'b0}:a;
assign y3={a+a}+(a+a); assign e3={a[6:0],1'b0}+{a,1'b0}; assign y4=|(a+a)?1:2; assign e4=a[6:0]!=0?1:2; assign y5=(a+a==9'h100); assign e5=a==128;
endmodule
