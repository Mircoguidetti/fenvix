module t(input clk, input [7:0] a, input c, output [15:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5,y6,e6);
assign y=a+'1; assign e={8'd0,a}+16'hffff; assign y1=c?'1:4'd0; assign e1=c?16'hffff:0; assign y2=4'sd8+a; assign e2=8+a; assign y3=1'sb1; assign e3=16'hffff;
assign y4=(a=='1); assign e4=a==255; assign y5=16'sh8+4'sb1000; assign e5=0; assign y6=-4'sd8>>>1; assign e6=16'd4-16'd0;
endmodule
