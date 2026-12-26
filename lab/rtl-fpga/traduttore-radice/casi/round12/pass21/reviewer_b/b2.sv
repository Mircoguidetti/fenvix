module bd #(parameter D=2)(output [7:0] y); localparam int K=7/D; assign y=K; endmodule
module be #(parameter D=2.0)(output [7:0] y); localparam int K=7/D; assign y=K; endmodule
module bf #(parameter CLK=50, parameter BAUD=4)(output [7:0] y); localparam int K=CLK/BAUD; assign y=K; endmodule
module t_c1(input clk, output [7:0] y1,y2,y3,e1,e2,e3); bd #(.D(2.0)) u(y1); bd #(.D(3.0)) v(y2); bd w(y3); assign e1=4; assign e2=2; assign e3=3; endmodule
module t_c2(input clk, output [7:0] y1,y2,y3,e1,e2,e3); be #(.D(2)) u(y1); be #(.D(3)) v(y2); be w(y3); assign e1=3; assign e2=2; assign e3=4; endmodule
module t_c3(input clk, output [7:0] y1,y2,e1,e2); bf #(.CLK(50.0)) u(y1); bf #(.CLK(50.0),.BAUD(4)) v(y2); assign e1=13; assign e2=13; endmodule
