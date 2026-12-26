module inv(input [1:0] a, output [1:0] y); parameter P=0; assign y = {a[0]^1'b1,a[1]}; endmodule
module t(input clk, input [7:0] a, output [7:0] y,e,y1,e1);
wire [1:0] p [0:3]; wire [1:0] q[3:0]; wire [1:0] q2[0:3]; assign {p[0],p[1],p[2],p[3]}=a;
inv u[3:0](.a(p),.y(q)); inv v[0:3](.a(p),.y(q2));
assign y={q[3],q[2],q[1],q[0]}; assign y1={q2[0],q2[1],q2[2],q2[3]};
wire [1:0] r[0:3]; for (genvar g=0;g<4;g++) assign r[g]={p[g][0]^1'b1,p[g][1]};
assign e={r[0],r[1],r[2],r[3]}; assign e1=e;
endmodule
