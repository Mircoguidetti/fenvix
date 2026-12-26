package rp; typedef struct packed {logic [3:0] a; logic [3:0] b;} p1; typedef struct packed {logic [5:0] a; logic [1:0] b;} p2; typedef enum logic [1:0] {A,B} e1; typedef enum logic [2:0] {C,D} e2; endpackage
module qr #(parameter P=5)(output [15:0] y); assign y={$bits(P),P}; endmodule
module qw #(parameter P=5)(output [15:0] y); assign y={P,1'b1}; endmodule
module qt #(parameter type T=logic)(input [7:0] a, output [15:0] y); T x; assign x=a; assign y={8'($bits(T)),8'(x.a)}; endmodule
module qu #(parameter type T=logic)(input [7:0] a, output [15:0] y); T x; assign x=T'(a); assign y=x; endmodule
module qv #(parameter P=5, parameter [7:0] Q=1)(output [15:0] y); assign y={P,Q,1'b1}; endmodule
module t_r1(input clk, output [15:0] y1,y2,y3,y4,e1,e2,e3,e4); qw #(.P(4'd9)) a(y1); qw #(.P(8'd9)) b(y2); qw #(.P(9)) c(y3); qw #(.P(4'sd9)) d(y4); assign e1={4'd9,1'b1}; assign e2=19; assign e3=19; assign e4={4'd9,1'b1}; endmodule
module t_r2(input clk, input [7:0] a, output [15:0] y1,y2,e1,e2); qt #(.T(rp::p1)) u(a,y1); qt #(.T(rp::p2)) v(a,y2); assign e1={8'd8,4'd0,a[7:4]}; assign e2={8'd8,2'd0,a[7:2]}; endmodule
module t_r3(input clk, input [7:0] a, output [15:0] y1,y2,y3,y4,e1,e2,e3,e4); qu #(.T(logic [5:0])) u(a,y1); qu #(.T(logic signed [5:0])) v(a,y2); qu #(.T(logic [0:5])) w(a,y3); qu #(.T(byte)) x(a,y4); assign e1=a[5:0]; assign e2={{10{a[5]}},a[5:0]}; assign e3=a[5:0]; assign e4={{8{a[7]}},a}; endmodule
module qx #(parameter P=5)(input signed [7:0] a, output y); assign y=a<P; endmodule
module t_r4(input clk, input signed [7:0] a, output y1,y2,y3,e1,e2,e3); qx #(.P(8'd9)) u(a,y1); qx #(.P(8'sd9)) v(a,y2); qx #(.P(9)) w(a,y3); wire [7:0] b=a; assign e1=b<9; assign e2=a<9; assign e3=a<9; endmodule
module qs #(parameter P="A")(output [31:0] y); assign y={P,8'd1}; endmodule
module t_r5(input clk, output [31:0] y1,y2,y3,y4,e1,e2,e3,e4); qs u(y1); qs #("AB") v(y2); qs #(8'h42) w(y3); qs #("B") x(y4); assign e1={"A",8'd1}; assign e2={"AB",8'd1}; assign e3={"B",8'd1}; assign e4={"B",8'd1}; endmodule
module qf #(parameter real F=1.0)(output [15:0] y); assign y=int'(F*10); endmodule
module t_r6(input clk, output [15:0] y1,y2,y3,e1,e2,e3); qf #(1.5) u(y1); qf #(1.54) v(y2); qf #(3) w(y3); assign e1=15; assign e2=15; assign e3=30; endmodule
module qa #(parameter logic [3:0] P[2]='{1,2}, parameter N=2)(input i, output [15:0] y); assign y={P[1],P[0],4'(N),3'd0,i}; endmodule
module t_r7(input clk, input i, output [15:0] y1,y2,y3,e1,e2,e3); qa u(i,y1); qa #(.P('{3,2})) v(i,y2); qa #('{2,1},3) w(i,y3); assign e1={4'd2,4'd1,4'd2,3'd0,i}; assign e2={4'd2,4'd3,4'd2,3'd0,i}; assign e3={4'd1,4'd2,4'd3,3'd0,i}; endmodule
module qp #(parameter rp::p1 C='{1,2})(output [15:0] y); assign y={C.a,C.b,C}; endmodule
module t_r8(input clk, output [15:0] y1,y2,y3,e1,e2,e3); qp u(y1); qp #('{a:3,b:4}) v(y2); qp #('{b:3,a:4}) w(y3); assign e1=16'h1212; assign e2=16'h3434; assign e3=16'h4343; endmodule
