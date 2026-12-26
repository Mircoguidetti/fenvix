module bg #(parameter EN=1)(input [3:0] a, output [3:0] y); assign y=a&{4{EN}}; endmodule
module bh(input clk, input [3:0] a, output [3:0] y); assign y=~a; endmodule
module chk #(parameter EN=1)(input [3:0] a); logic [3:0] z; assign z=a&{4{EN}}; endmodule
module br #(parameter N=3, parameter EN=1)(input [3:0] a, output [3:0] y); generate if(N==0) assign y=a&{4{EN}}; else br #(.N(N-1),.EN(1'b1)) r(a,y); endgenerate endmodule
module bd #(parameter D=2)(input [7:0] a, output [7:0] y); assign y=a/D; endmodule
module t_b1(input clk, input [3:0] a, output [3:0] y, e, output [3:0] y2, e2); bh u(clk,a,y2); bind bh chk #(.EN(1'b1)) c(.a(a)); assign y=u.c.z; assign e=a; assign e2=~a; endmodule
module t_b2(input clk, input [3:0] a, output [3:0] y, e); br u(a,y); assign e=a; endmodule
module t_b3(input clk, input [7:0] a, output [7:0] y1,y2,e1,e2); bd #(.D(2.0)) u(a,y1); bd #(.D(3.0)) v(a,y2); assign e1=a/2+a[0]; assign e2=a/3+(a%3==2); endmodule
module t_b4(input clk, input [7:0] a, output [3:0] y, e, output [3:0] y2, e2); bg #(.EN(1'b1)) u[1:0]({2{a[3:0]}},{y,y2}); assign e=a; assign e2=a; endmodule
module t_b5(input clk, input [3:0] a, output [3:0] y, e); generate if(1) begin: g bg u(a,y); end endgenerate defparam g.u.EN=1'b1; assign e=a; endmodule
module t_b6 #(parameter EN=1)(input clk, input [3:0] a, output [3:0] y, e); localparam E=EN[0]; bg #(E) u(a,y); assign e=a; endmodule
module bq #(parameter EN=0, W=2)(input [3:0] a, output [15:0] y); assign y={EN,a}<<1; endmodule
module t_b7(input clk, input [3:0] a, output [15:0] y1,y2,y3,e1,e2,e3); bq #(.EN('0)) u(a,y1); bq #(.EN('b0)) v(a,y2); bq #(.W(2'd2)) w(a,y3); assign e1=a<<1; assign e2=a<<1; assign e3=a<<1; endmodule
module bz #(parameter EN=1)(input [3:0] a, output [15:0] y); assign y=~EN+a; endmodule
module t_b8(input clk, input [3:0] a, output [15:0] y,e,y2,e2); bz #(.EN(1>0)) u(a,y); bz #(.EN($bits(a)==4)) v(a,y2); assign e=16'hfffe+a; assign e2=16'hfffe+a; endmodule
