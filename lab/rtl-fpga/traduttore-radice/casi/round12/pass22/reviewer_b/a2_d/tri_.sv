module t(input clk, input a, output y,e,y1,e1, y2,e2);
tri1 w; tri0 v; wire u; pullup(u); assign y=w^a; assign e=!a; assign y1=v^a; assign e1=a; assign y2=u; assign e2=1;
endmodule
