module inv(input [1:0] a, input c, output [1:0] y); assign y = {a[0]^c,a[1]}; endmodule
module t(input clk, input [7:0] a, input c, output [7:0] y,e,y1,e1);
inv u[3:0](.a(a),.c(c),.y(y)); inv v[0:3](.a(a),.c(c),.y(y1));
genvar g; for (g=0;g<4;g++) assign e[2*g+:2] = {a[2*g]^c,a[2*g+1]}; assign e1=e;
endmodule
