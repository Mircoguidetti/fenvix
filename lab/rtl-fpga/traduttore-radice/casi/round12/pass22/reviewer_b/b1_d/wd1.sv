module t(input clk, input [95:0] a,b, input [6:0] s, input c, output logic [95:0] y,e,y1,e1,y2,e2,y3,e3, output logic y4,e4,y5,e5, output logic [199:0] y6,e6);
wire signed [95:0] sa=a, sb=b; assign y=a/b[70:0]; assign e = b[70:0]==0?0:(a-(a%b[70:0]))/b[70:0]; assign y1=sa>>>s; wire [191:0] x={{96{a[95]}},a}; wire [191:0] x1=x>>s; assign e1=x1[95:0];
assign y2=a*b; wire [191:0] p= {96'd0,a[47:0]}*b + (({96'd0,a[95:48]}*{48'd0,b[47:0]})<<48); assign e2=p[95:0]; assign y3=-a; assign e3=~a+1; assign y4=sa<sb; assign e4=a[95]!=b[95]?a[95]:a<b; assign y5=sa>=96'sd5; assign e5=!a[95]&&a>=5;
assign y6={a,b}<<s; assign e6={8'd0,a,b}*(200'd1<<s);
endmodule
