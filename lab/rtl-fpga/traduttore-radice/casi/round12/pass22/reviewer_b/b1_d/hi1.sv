module chk(input clk, input [7:0] q, output logic [7:0] s); always_ff @(posedge clk) s<=s+q; endmodule
module sub(input clk, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) q<=a; function [7:0] f(input [7:0] x); f=x+1; endfunction endmodule
bind sub chk ch(.clk(clk),.q(q),.s());
module t(input clk, input [7:0] a, output [7:0] y,e,y1,e1,output [7:0] \y.2 , e2, y__DOT__q, output [7:0] \u.q );
sub u(clk,a,y); assign e=u.q; assign y1=u.f(a); assign e1=a+1; assign \y.2 =u.ch.s; assign e2=u.ch.s; assign y__DOT__q=a^1; assign \u.q =a^2;
wire [7:0] u__DOT__q=a+3; wire [7:0] \u.ch.s =a; assign unused=^u__DOT__q^^\u.ch.s ;
endmodule
