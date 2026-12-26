module t(input clk, input [7:0] a, input signed [3:0] s, output logic [31:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5);
assign y=2**a[3:0]; assign e=1<<a[3:0]; assign y1=a**2; assign e1=a*a; assign y2=(-2)**a[3:0]; assign e2=a[0]?-(1<<a[3:0]):(1<<a[3:0]); assign y3=2**s; assign e3=s<0?0:1<<s[2:0]; assign y4=s**3; assign e4=s*s*s; assign y5=3**a[2:0]; always_comb begin e5=1; for(int i=0;i<a[2:0];i++) e5*=3; end
endmodule
