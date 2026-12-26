module t(input clk, input [31:0] a, input [2:0] s, output [7:0] y,e,y1,e1,y2,e2,y3,e3,y4,e4,y5,e5);
logic [3:0][7:0] v; assign v=a; typedef struct packed {logic [1:0][7:0] h; logic [15:0] l;} st; st q; assign q=a;
assign y=8'({v[1],v[0]}>>4); assign e=a[11:4]; assign y1=8'(v[2:1]>>4); assign e1=a[19:12]; assign y2=8'(q.h>>4); assign e2=a[27:20];
assign y3=8'((v ^ 32'd5)>>s); wire [31:0] z=(a^5)>>s; assign e3=z[7:0]; 
function [7:0] f(input [3:0][7:0] x); f=8'(x>>8); endfunction assign y4=f(a); assign e4=a[15:8];
assign y5=8'(v[s[1:0]][7:4]); assign e5=(a>>(8*s[1:0]+4))&15;
endmodule
