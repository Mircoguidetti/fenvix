module m(input [7:0] q [0:3], input [1:0] i, output [7:0] y); assign y=q[i]; endmodule
module t(input [7:0] a, b, c, d, input [1:0] i, output [7:0] y); wire [7:0] p [3:0]; assign p[0]=a; assign p[1]=b; assign p[2]=c; assign p[3]=d; m u(p,i,y); endmodule
