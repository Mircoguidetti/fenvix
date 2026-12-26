module t(input clk, input [7:0] a, input c, output logic [7:0] y,e,y1,e1,y2,e2);
let mx(p,q)=(p>q)?p:q; assign y=mx(a,8'd9); assign e=a>9?a:9; assign y1=a[0] -> a[1]; assign e1=!a[0]||a[1]; assign y2=a[0] <-> a[1]; assign e2=a[0]==a[1];
endmodule
