module t(input clk, input [7:0] a, b, output y,e, y1,e1, y2,e2, output [8:0] y3,e3);
assign y = (a+b)>8'd200; assign e = 8'(a+b) > 200;
assign y1 = (a+b)>200; assign e1 = ({1'b0,a}+{1'b0,b}) > 200;
assign y2 = &(a+b); wire [7:0] s=a+b; assign e2 = s==255;
assign y3 = {1'b0,a+b}; assign e3={1'b0,s};
endmodule
