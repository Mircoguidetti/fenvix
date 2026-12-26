module ta(input oe, input d, output y); wire w; assign w = oe ? d : 1'bz; assign y=w; endmodule
module tb_(input d, output y); wire w; assign w=d; assign y = w === 1'bz; endmodule
module pa(input d, output y); wire w; pullup(w); assign w=d?1'b0:1'bz; assign y=w; endmodule
module pb(input a, b, output y); wire w; assign w=a; assign w=b; assign y=w; endmodule
module t_n1(input clk, input oe, input d, output y, y2, e2); ta u(oe,d,y); tb_ v(d,y2); assign e2=0; endmodule
module t_n2(input clk, input d, a, b, output y, y2); pa u(d,y); pb v(a,b,y2); endmodule
module t_n3(input clk, input d, output y2, e2); tb_ v(d,y2); assign e2=0; endmodule
module t_n4(input clk, input a, b, output y2); pb v(a,b,y2); endmodule
